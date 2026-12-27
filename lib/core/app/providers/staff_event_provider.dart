import 'package:flutter/foundation.dart';
import 'package:fwz/core/app/providers/events_provider.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:fwz/data/models/event/event_model.dart';

/// The event a staff account acts for: picked on Select Event, kept
/// across launches, cleared on sign-out.
class StaffEventProvider extends ChangeNotifier {
  StaffEventProvider._() : _eventId = AppStorage.getStaffEventId();
  static final StaffEventProvider instance = StaffEventProvider._();

  String? _eventId;
  String? get eventId => _eventId;

  /// The router sends staff to Select Event while this is false.
  bool get hasEvent => _eventId != null;

  EventModel? _event;

  /// The full event; null until [resolve] finds a restored id in GET /events.
  EventModel? get event => _event;

  Future<void>? _resolving;

  /// Makes [event] the staff account's event.
  Future<void> select(EventModel event) async {
    _eventId = event.id;
    _event = event;
    notifyListeners();
    await AppStorage.setStaffEventId(event.id);
  }

  /// Turns a restored id into the full event. An ended or missing event is
  /// dropped; a failed request keeps the id for the next call.
  Future<void> resolve() {
    if (_eventId == null || _event != null) return Future.value();
    return _resolving ??= _resolve();
  }

  Future<void> _resolve() async {
    try {
      final events = EventsProvider.instance;
      await events.load();
      final id = _eventId;
      if (!events.hasData || id == null) return;
      final match = events.find(id);
      if (match == null || match.isEnded) {
        await clear();
      } else {
        _event = match;
        notifyListeners();
      }
    } finally {
      _resolving = null;
    }
  }

  /// Sign-out, or the stored event no longer exists.
  Future<void> clear() async {
    if (_eventId == null && _event == null) return;
    _eventId = null;
    _event = null;
    notifyListeners();
    await AppStorage.setStaffEventId(null);
  }
}
