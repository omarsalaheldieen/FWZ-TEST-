import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/app/providers/events_provider.dart';
import 'package:fwz/core/app/providers/tickets_provider.dart';
import 'package:fwz/core/cache/cache_first_load.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/data/repositories/event_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The event the user is inside, or the featured one when none was
/// chosen. Source of truth for every event-scoped screen.
class EventProvider extends ChangeNotifier {
  EventProvider._() {
    // The list and this provider hold copies of the same events; keep the
    // newest one on both sides.
    EventsProvider.instance.addListener(_adoptFresherListCopy);
  }
  static final EventProvider instance = EventProvider._();

  final EventRepository _repo = EventRepository.instance;

  // State
  bool _isLoading = false;

  /// True only while there is nothing to show yet; background refreshes of
  /// an already shown event stay silent.
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null && !_isLoading;

  // Data
  EventModel? _event;
  EventModel? get event => _event;
  bool get hasData => _event != null;

  List<SponsorModel> get sponsors => _event?.sponsors ?? const [];

  /// Day by id from the current event's embedded days.
  EventDayModel? fullDayDetail(String? dayId) {
    if (dayId == null) return null;
    for (final day in eventDays) {
      if (day.id == dayId) return day;
    }
    return null;
  }

  // Convenience
  String get eventTitle => _event?.title ?? '';
  String get eventDescription => _event?.description ?? '';
  String get venueName => _event?.venueName ?? 'TBA';
  bool get hasVenue => _event?.hasVenue ?? false;
  String? get venueMapLink => _event?.venueMapLink;
  List<EventDayModel> get eventDays => _event?.days ?? const [];

  /// Route key (slug or id) of the current event; null before selection.
  String? get currentKey => _event?.routeKey ?? _requestedKey;

  // Internal
  String? _requestedKey;
  bool _loaded = false;
  int _generation = 0;

  /// Event key + language the shown detail was loaded for (a copy from the
  /// events list still renders, but a fresh detail is wanted for it).
  final ShownFor _shown = ShownFor();

  bool _matches(EventModel? e, String key) =>
      e != null && (e.id == key || e.slug == key);

  /// Loads the selected event, or the featured one when none was chosen.
  /// Idempotent.
  Future<void> load() async {
    if (_isLoading || _loaded) return;
    final key = _requestedKey;
    if (key != null) return _fetch(key);
    return _loadFeatured();
  }

  /// Makes [idOrSlug] the current event. Renders instantly from the events
  /// list cache when possible, then refreshes from GET /events/:idOrSlug.
  Future<void> select(String idOrSlug) async {
    if (_matches(_event, idOrSlug) || _requestedKey == idOrSlug) {
      if (_loaded || _isLoading) return;
      return _fetch(idOrSlug);
    }

    _requestedKey = idOrSlug;
    _loaded = false;
    _errorMessage = null;
    _event = EventsProvider.instance.find(idOrSlug);
    notifyListeners();
    EventScope.sync(_event?.id);
    return _fetch(idOrSlug);
  }

  /// Respects the cache's fresh window (no request inside it).
  Future<void> reload() {
    final key = currentKey;
    return key != null ? _fetch(key) : _loadFeatured();
  }

  /// Pull-to-refresh / retry: always the network; the shown event stays.
  Future<void> refresh() {
    final key = currentKey;
    if (key == null) return _loadFeatured(force: true);
    return _fetch(key, force: true);
  }

  void reset() {
    _generation++;
    _event = null;
    _requestedKey = null;
    _shown.clear();
    _isLoading = false;
    _errorMessage = null;
    _loaded = false;
    notifyListeners();
  }

  /// A list refresh brought a newer copy of the current event.
  void _adoptFresherListCopy() {
    final current = _event;
    if (current == null) return;
    final listed = EventsProvider.instance.find(current.id);
    if (listed == null || !current.updatedAt.isBefore(listed.updatedAt)) {
      return;
    }
    _event = listed;
    notifyListeners();
  }

  Future<void> _loadFeatured({bool force = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final events = EventsProvider.instance;
    await (force ? events.refresh() : events.load());
    final featured = pickFeaturedEvent(events.events);
    if (featured == null) {
      _isLoading = false;
      _loaded = events.hasData;
      if (events.hasError) {
        _errorMessage = appL10n().eventLoadError;
      }
      notifyListeners();
      return;
    }
    _requestedKey = featured.routeKey;
    _event = featured;
    // Fallback for staff and deep links: no attendee catalogs.
    EventScope.sync(featured.id, loadCatalogs: false);
    return _fetch(featured.routeKey, force: force);
  }

  Future<void> _fetch(String key, {bool force = false}) async {
    final generation = ++_generation;
    bool isCurrent() => generation == _generation;
    final shown = _matches(_event, key) && _shown.matches(key);
    _isLoading = !_matches(_event, key);
    _errorMessage = null;
    notifyListeners();

    // Saved detail first (no shimmer on a cold start / deep link), then the
    // network unless the saved copy is still fresh.
    await loadCacheFirst<EventModel>(
      peek: () => _repo.peekEvent(key),
      fetch: (force) => _repo.getEvent(key, force: force),
      hasData: shown,
      isCurrent: isCurrent,
      force: force,
      apply: (detail, {required fromCache}) {
        _event = detail;
        _requestedKey = detail.routeKey;
        _shown.mark(key);
        _loaded = true;
        _isLoading = false;
        EventsProvider.instance.upsert(detail);
        notifyListeners();
        EventScope.sync(detail.id);
      },
      onError: (e, st, {required hadData}) {
        AppLogger().error('[EventProvider] load failed for $key', e, st);
        // A copy from the list or the cache stays usable; only report when
        // empty.
        if (_event == null) {
          _errorMessage = appL10n().eventLoadError;
        }
      },
    );
    if (!isCurrent()) return;

    _isLoading = false;
    notifyListeners();
    EventScope.sync(_event?.id);

    // Ticket views read day details from here.
    TicketsProvider.instance.refreshDayIndex();
  }
}
