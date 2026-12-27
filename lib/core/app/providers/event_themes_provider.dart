import 'dart:async';

import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/data/models/theme/event_theme_model.dart';
import 'package:fwz/data/repositories/theme_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Event themes by id (GET /themes/:id). [themeFor] answers at once and
/// loads in the background; listeners rebuild when a theme arrives.
class EventThemesProvider extends ChangeNotifier {
  EventThemesProvider._();
  static final EventThemesProvider instance = EventThemesProvider._();

  final ThemeRepository _repo = ThemeRepository.instance;
  final Map<String, EventThemeModel> _themes = {};
  final Map<String, Future<void>> _inFlight = {};
  final Map<String, Future<void>> _forced = {};

  /// Theme of [themeId] now: loaded, else saved in memory, else
  /// [EventThemeModel.fallback] while it loads. No id → the fallback.
  EventThemeModel themeFor(String? themeId) {
    final id = themeId?.trim();
    if (id == null || id.isEmpty) return EventThemeModel.fallback;
    final known = _themes[id];
    if (known != null) return known;
    final saved = _repo.peekThemeSync(id);
    if (saved != null) {
      _themes[id] = saved.data;
      if (!saved.isFresh) unawaited(load(id));
      return saved.data;
    }
    unawaited(load(id));
    return EventThemeModel.fallback;
  }

  /// Loads every theme in [themeIds] (events list); concurrent callers
  /// share one request per id.
  Future<void> prefetch(Iterable<String?> themeIds) =>
      Future.wait(_ids(themeIds).map(load));

  /// Pull-to-refresh: [themeIds] from the network, like the other
  /// providers' `refresh()`; the 10 s request floor still applies and a
  /// failed request keeps the shown theme.
  Future<void> refresh(Iterable<String?> themeIds) =>
      Future.wait(_ids(themeIds).map((id) => load(id, force: true)));

  /// The saved copy first, then the network unless it is fresh. [force]
  /// waits for a running load, then asks the network; forced loads are
  /// shared.
  Future<void> load(String id, {bool force = false}) {
    if (force) {
      return _forced[id] ??= (_inFlight[id] ?? Future<void>.value())
          // The earlier load already logged its own error.
          .catchError((Object _) {})
          .then((_) => _load(id, true))
          // Block body: an arrow would return this future and wait on itself.
          .whenComplete(() {
            _forced.remove(id);
          });
    }
    return _inFlight[id] ??= _load(id, false).whenComplete(() {
      _inFlight.remove(id);
    });
  }

  static Set<String> _ids(Iterable<String?> themeIds) => themeIds
      .map((id) => id?.trim())
      .whereType<String>()
      .where((id) => id.isNotEmpty)
      .toSet();

  Future<void> _load(String id, bool force) async {
    try {
      if (!force && !_themes.containsKey(id)) {
        final saved = await _repo.peekTheme(id);
        if (saved != null) {
          _set(id, saved.data);
          if (saved.isFresh) return;
        }
      }
      _set(id, await _repo.getTheme(id, force: force));
    } catch (e, st) {
      // The fallback (or the saved theme) stays.
      log.error('[EventThemesProvider] load $id failed', e, st);
    }
  }

  void _set(String id, EventThemeModel theme) {
    log.info('[EventThemesProvider] $id ${theme.key} ${theme.radius}');
    if (_themes[id] == theme) return;
    _themes[id] = theme;
    notifyListeners();
  }
}
