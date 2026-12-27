import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/data/repositories/event_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Today's day of the selected event (`GET /event-days/today`, signed in
/// only). Guests and no event settle at once with nothing.
class EventDayProvider extends ChangeNotifier {
  EventDayProvider._();
  static final EventDayProvider instance = EventDayProvider._();

  static const _tag = '[EventDayProvider]';

  // State
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _loaded = false;
  bool get hasData => _loaded;

  // Data
  EventDayModel? _today;

  /// Today's day of the selected event; null when it has none today.
  EventDayModel? get today => _today;

  /// Last server "today" from any event, kept across event switches so
  /// "is this day over" works on screens that span events.
  String? _lastServerDate;

  /// Server "today" as YYYY-MM-DD; null until a day was reported. Use it
  /// instead of DateTime.now() for every "today" check.
  String? get todayDateString => _today?.date ?? _lastServerDate;

  final EventRepository _repo = EventRepository.instance;

  /// Event the day belongs to (follows [EventScope]).
  String? _eventId;

  /// Drops responses that belong to an older request, event or session.
  int _generation = 0;

  // Public API
  /// Called on sign-in. No-op if already loaded or loading.
  Future<void> load() async {
    if (_loaded || _isLoading) return;
    return _fetch();
  }

  /// Explicit refresh (pull-to-refresh, resume: the day may have rolled
  /// over).
  Future<void> reload() => _fetch();

  /// Called by EventScope when the selected event changes: the old event's
  /// day must not answer for this one.
  void scopeToEvent(String eventId) {
    if (eventId == _eventId) return;
    _eventId = eventId;
    _generation++;
    _today = null;
    _isLoading = false;
    _loaded = false;
    notifyListeners();
    _fetch();
  }

  /// Sign-out. The last server date stays (not user data).
  void reset() {
    _generation++;
    _today = null;
    _isLoading = false;
    _loaded = false;
    notifyListeners();
  }

  Future<void> _fetch() async {
    final generation = ++_generation;
    final eventId = _eventId ?? EventScope.eventId;
    // Guests and the events home (no event): settled, nothing to fetch.
    if (eventId == null || !await _hasSession()) {
      if (generation != _generation) return;
      _today = null;
      _loaded = true;
      _isLoading = false;
      notifyListeners();
      return;
    }
    _eventId ??= eventId;

    _isLoading = true;
    notifyListeners();

    EventDayModel? today;
    try {
      today = await _repo.getTodayEventDay(eventId: eventId);
      log.info('$_tag today ($eventId) = ${today?.date ?? "(none)"}');
    } catch (e, st) {
      log.error('$_tag load failed', e, st);
      // Fail-soft: an unknown "today" means no day counts as over.
    }
    if (generation != _generation) return;
    _today = today;
    if (today != null && today.date.isNotEmpty) _lastServerDate = today.date;
    _loaded = true;
    _isLoading = false;
    notifyListeners();
  }

  static Future<bool> _hasSession() async {
    try {
      final token = await SecureStorageService.getAccessToken();
      return token != null && token.isNotEmpty;
    } catch (e, st) {
      log.error('$_tag token read failed', e, st);
      return false;
    }
  }
}
