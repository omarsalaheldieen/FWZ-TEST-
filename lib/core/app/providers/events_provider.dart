import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/app/providers/event_themes_provider.dart';
import 'package:fwz/core/cache/cache_first_load.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/data/repositories/event_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Every public event (GET /events) for the events home; no auth required.
class EventsProvider extends ChangeNotifier {
  EventsProvider._();
  static final EventsProvider instance = EventsProvider._();

  final EventRepository _repo = EventRepository.instance;

  // State
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  AppError? _error;
  AppError? get error => _error;
  bool get hasError => _error != null && !_isLoading;

  bool _loaded = false;
  bool get hasData => _loaded;

  // Data
  List<EventModel> _events = const [];
  List<EventModel> get events => _events;

  Future<void>? _inFlight;

  /// Drops results of an older load (a refresh started meanwhile).
  int _generation = 0;

  /// Language the shown list was loaded in.
  final ShownFor _shown = ShownFor();

  /// Idempotent; concurrent callers share one request. Renders the saved
  /// list first when there is one (see ApiCache).
  Future<void> load() {
    if (_loaded) return Future.value();
    return _inFlight ??= _fetch();
  }

  /// Respects the cache's fresh window (no request inside it).
  Future<void> reload() => _inFlight ??= _fetch();

  /// Pull-to-refresh / retry: always the network; the shown list stays.
  Future<void> refresh() => _inFlight = _fetch(force: true);

  /// Cached event whose id or slug is [idOrSlug].
  EventModel? find(String idOrSlug) {
    for (final e in _events) {
      if (e.id == idOrSlug || e.slug == idOrSlug) return e;
    }
    return null;
  }

  /// Swaps in a fresher copy of a listed event (from GET /events/:idOrSlug)
  /// so the home never shows older data than the event page.
  void upsert(EventModel event) {
    final index = _events.indexWhere((e) => e.id == event.id);
    if (index < 0 || !_events[index].updatedAt.isBefore(event.updatedAt)) {
      return;
    }
    _events = List.unmodifiable([..._events]..[index] = event);
    notifyListeners();
  }

  Future<void> _fetch({bool force = false}) async {
    final generation = ++_generation;
    bool isCurrent() => generation == _generation;
    // Loading UI only while nothing is shown; refreshes stay silent.
    final shown = _loaded && _shown.matches();
    _isLoading = !shown;
    _error = null;
    notifyListeners();

    await loadCacheFirst<List<EventModel>>(
      peek: _repo.peekEvents,
      fetch: (force) => _repo.getEvents(force: force),
      hasData: shown,
      isCurrent: isCurrent,
      force: force,
      apply: (events, {required fromCache}) {
        _events = List.unmodifiable(events);
        // Pull-to-refresh reloads every listed theme too.
        final themes = EventThemesProvider.instance;
        final themeIds = events.map((e) => e.themeId);
        unawaited(force ? themes.refresh(themeIds) : themes.prefetch(themeIds));
        _shown.mark();
        _loaded = true;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e, st, {required hadData}) {
        AppLogger().error('[EventsProvider] load failed', e, st);
        // A shown (saved) list stays; the error only matters when empty.
        if (hadData) return;
        _error = e is DioException && e.error is AppError
            ? e.error as AppError
            : AppError(code: AppErrorCode.unknown);
      },
    );

    if (!isCurrent()) return;
    _isLoading = false;
    _inFlight = null;
    notifyListeners();
  }
}
