import 'package:flutter/foundation.dart';
import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/cache/cache_first_load.dart';
import 'package:fwz/core/services/logger/app_logger.dart';

/// Cache-first load flow shared by the event-scoped list providers:
/// loading, error and shown state plus [load], [reload] and [refresh].
mixin EventCatalogLoad<T> on ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null && !_isLoading;
  bool get hasData => catalogLoaded;

  bool _loaded = false;

  /// A load finished for the current scope (see [keepsLoadedOnFailure]).
  bool get catalogLoaded => _loaded;

  bool _requested = false;

  /// A screen asked for the list this session (survives [reset]).
  bool get isInUse => _requested;

  /// Drops responses that belong to an older request, event or reset.
  int _generation = 0;

  /// Event and language the list on screen was loaded for.
  final ShownFor _shown = ShownFor();

  // Hooks
  /// Log tag, e.g. `[RafflesProvider]`.
  @protected
  String get catalogTag;

  /// Error shown when nothing is on screen and the load fails.
  @protected
  String get catalogErrorMessage;

  /// A failed load still counts as loaded ("attempted").
  @protected
  bool get keepsLoadedOnFailure => true;

  /// Event the request is for; null waits for EventScope.
  @protected
  String? resolveCatalogEventId() => EventScope.requestEventId;

  /// False stops the load before any request (e.g. no session).
  @protected
  Future<bool> prepareCatalogLoad() async => true;

  @protected
  Future<Cached<T>?> peekCatalog(String eventId);

  /// [peekCatalog] from memory only (no await); null: not in memory, or
  /// the provider has no sync peek.
  @protected
  Cached<T>? peekCatalogSync(String eventId) => null;

  /// The saved list may only show after [prepareCatalogLoad] (a session
  /// check): no restore before it.
  @protected
  bool get syncPeekNeedsSession => false;

  @protected
  Future<T> fetchCatalog(String eventId, {required bool force});

  @protected
  void applyCatalog(T data);

  @protected
  void clearCatalog();

  /// Extra state to clear in [reset].
  @protected
  void onCatalogReset() {}

  // Public API
  /// First mount of any consumer; no-op if loaded or in flight.
  Future<void> load() async {
    _requested = true;
    if (_loaded || _isLoading) return;
    return loadCatalog();
  }

  /// Event entry, sign-in, language switch or resume (fresh window applies).
  Future<void> reload() {
    _requested = true;
    return loadCatalog();
  }

  /// Error retry or pull-to-refresh: always the network (10 s floor).
  Future<void> refresh() {
    _requested = true;
    return loadCatalog(force: true);
  }

  void reset() {
    _generation++;
    clearCatalog();
    _shown.clear();
    _isLoading = false;
    _errorMessage = null;
    _loaded = false;
    onCatalogReset();
    notifyListeners();
  }

  // Fetch
  @protected
  Future<void> loadCatalog({bool force = false}) async {
    // Before the first await: back on an event whose list is in memory, it
    // shows in the same frame the switch emptied the old one.
    if (!force && !syncPeekNeedsSession) _restoreFromMemory();
    if (!await prepareCatalogLoad()) return;
    // No event yet: stay loading until the event id is known
    final eventId = resolveCatalogEventId();
    if (eventId == null) return;
    final generation = ++_generation;
    bool isCurrent() => generation == _generation;
    // Another event's or language's list counts as nothing shown
    final shown = _loaded && _shown.matches(eventId);
    // Before the first await so a concurrent load() sees it
    _isLoading = !shown;
    _errorMessage = null;
    notifyListeners();

    await loadCacheFirst<T>(
      peek: () => peekCatalog(eventId),
      peekSync: () => peekCatalogSync(eventId),
      fetch: (force) => fetchCatalog(eventId, force: force),
      hasData: shown,
      isCurrent: isCurrent,
      force: force,
      apply: (data, {required fromCache}) {
        applyCatalog(data);
        _shown.mark(eventId);
        _loaded = true;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (e, st, {required hadData}) {
        AppLogger().error('$catalogTag load failed', e, st);
        // A shown (saved) list stays
        if (hadData) return;
        _errorMessage = catalogErrorMessage;
      },
    );
    if (!isCurrent()) return;
    if (keepsLoadedOnFailure) _loaded = true;
    _isLoading = false;
    notifyListeners();
  }

  /// Applies the in-memory saved list for the event when nothing of this
  /// event is shown yet. The network load that follows refreshes it.
  void _restoreFromMemory() {
    final eventId = resolveCatalogEventId();
    if (eventId == null) return;
    if (_loaded && _shown.matches(eventId)) return;
    final cached = peekCatalogSync(eventId);
    if (cached == null) return;
    _generation++;
    applyCatalog(cached.data);
    _shown.mark(eventId);
    _loaded = true;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
