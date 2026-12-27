import 'dart:async';

import 'package:fwz/core/app/providers/events_provider.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum StaffEventFilter { all, live }

/// The events a staff member can act for, with an All / Live filter.
/// Picking one stores it and opens staff home.
class StaffSelectEventViewModel extends ChangeNotifier {
  final EventsProvider _events;
  final StaffEventProvider _staffEvent;

  StaffSelectEventViewModel({
    required EventsProvider events,
    required StaffEventProvider staffEvent,
  }) : _events = events,
       _staffEvent = staffEvent {
    _events.addListener(notifyListeners);
    _staffEvent.addListener(notifyListeners);
    // Staff sessions skip the events-home load at launch.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_events.load());
    });
  }

  StaffEventFilter _filter = StaffEventFilter.all;
  StaffEventFilter get filter => _filter;

  bool _isSelecting = false;

  bool get isLoading => !_events.hasData && !_events.hasError;
  bool get hasError => _events.hasError && !_events.hasData;
  String? get selectedEventId => _staffEvent.eventId;

  /// Live and upcoming events, nearest event day first. Announced-only
  /// teasers and ended events can't be operated.
  List<EventModel> get _manageable {
    final now = DateTime.now();
    return _events.events.where((e) => !e.isEnded && !e.isAnnounced).toList()
      ..sort((a, b) => EventModel.compareByNextDay(a, b, now));
  }

  List<EventModel> get liveEvents =>
      _manageable.where((e) => e.isOngoing).toList();

  List<EventModel> get upcomingEvents => _filter == StaffEventFilter.live
      ? const []
      : _manageable.where((e) => !e.isOngoing).toList();

  int get allCount => _manageable.length;
  int get liveCount => liveEvents.length;

  bool get isEmpty =>
      !isLoading && !hasError && liveEvents.isEmpty && upcomingEvents.isEmpty;

  void setFilter(StaffEventFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  Future<void> refresh() => _events.refresh();

  Future<void> select(BuildContext context, EventModel event) async {
    if (_isSelecting) return;
    _isSelecting = true;
    try {
      AnalyticsService.logStaffActionSelected(action: 'staff_event_selected');
      await _staffEvent.select(event);
      if (context.mounted) context.go(AppRoutes.staffHome);
    } finally {
      _isSelecting = false;
    }
  }

  @override
  void dispose() {
    _events.removeListener(notifyListeners);
    _staffEvent.removeListener(notifyListeners);
    super.dispose();
  }
}
