import 'dart:async';

import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/events_provider.dart';
import 'package:fwz/core/app/providers/featured_banners_provider.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/routing/banner_action_router.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/data/models/banner/banner_model.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/data/repositories/event_repository.dart';
import 'package:fwz/features/events_home/model/events_home_tab.dart';
import 'package:fwz/features/events_home/view/widgets/event_entry_gate.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Events home state: hero banners, section lists from [EventsProvider],
/// the open "Our Events" brand, and header actions.
class EventsHomeViewModel extends ChangeNotifier {
  EventsHomeViewModel() {
    _banners.addListener(notifyListeners);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      EventsProvider.instance.load();
      _banners.load();
    });
  }

  @override
  void dispose() {
    _banners.removeListener(notifyListeners);
    super.dispose();
  }

  static const upcomingPreviewCount = 3;

  FeaturedBannersProvider get _banners => FeaturedBannersProvider.instance;

  EventsProvider get _events => EventsProvider.instance;

  // State
  bool get isLoading => !_events.hasData && !_events.hasError;
  bool get hasError => !_events.hasData && _events.hasError;
  AppError? get error => _events.error;
  bool get isEmpty => _events.hasData && _events.events.isEmpty;

  // Hero
  /// Global banners, in the server's order.
  List<BannerModel> get heroBanners => _banners.banners;

  /// First load of the hero still running (later refreshes keep the slides).
  bool get isHeroLoading => !_banners.hasData;

  // Sections
  // PUBLISHED: live or upcoming; ANNOUNCED: upcoming teaser
  /// Published events happening now, nearest event day first (today's
  /// day, else the closest coming one).
  List<EventModel> get liveEvents => _sortedByNextDay(
    _events.events.where((e) => e.isPublished && e.isOngoing),
  );

  /// Published upcoming events (nearest day first), then announced teasers
  /// in the same order.
  List<EventModel> get upcomingEvents => [
    ..._sortedByNextDay(
      _events.events.where((e) => e.isPublished && e.isUpcoming),
    ),
    ..._sortedByNextDay(_events.events.where((e) => e.isAnnounced)),
  ];

  bool _showAllUpcoming = false;
  bool get showAllUpcoming => _showAllUpcoming;

  List<EventModel> get visibleUpcoming {
    final all = upcomingEvents;
    return _showAllUpcoming ? all : all.take(upcomingPreviewCount).toList();
  }

  bool get canExpandUpcoming => upcomingEvents.length > upcomingPreviewCount;

  void toggleUpcoming() {
    _showAllUpcoming = !_showAllUpcoming;
    notifyListeners();
  }

  /// Index of the expanded brand; -1 when all are collapsed.
  int _openBrand = 0;
  int get openBrand => _openBrand;

  void toggleBrand(int index) {
    _openBrand = _openBrand == index ? -1 : index;
    notifyListeners();
  }

  // Bottom bar
  EventsHomeTab _tab = EventsHomeTab.home;
  EventsHomeTab get currentTab => _tab;

  /// More builds on first visit, then stays alive in the IndexedStack.
  bool _moreVisited = false;
  bool get hasVisitedMore => _moreVisited;

  VoidCallback? _refreshMore;

  /// The More page registers its refresh here (null when it unmounts).
  void bindMoreRefresh(VoidCallback? refresh) => _refreshMore = refresh;

  void selectTab(EventsHomeTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    if (tab == EventsHomeTab.more) {
      // First visit builds the page (which loads itself); later visits
      // refresh it.
      if (_moreVisited) _refreshMore?.call();
      _moreVisited = true;
    }
    notifyListeners();
    AnalyticsService.logTabSwitched(tab: 'events_${tab.name}');
  }

  // Actions
  Future<void> refresh() =>
      Future.wait([_events.refresh(), _banners.refresh()]);

  // Banner taps open for the banner's event, else the featured one
  /// Whether tapping [banner] does something (same rule as the event page);
  /// an announced EVENT target shows no button.
  bool canOpenBanner(BannerModel banner) {
    if (!banner.isActionable) return false;
    if (banner.entityTarget != BannerEntityTarget.event) return true;
    final target = _events.find(banner.targetId!);
    return target == null || target.isPublished;
  }

  Future<void> openBanner(BuildContext context, BannerModel banner) {
    final event = _bannerEvent(banner);
    return BannerActionRouter.open(
      context,
      banner,
      // Scope the event modules before the target screen/sheet reads them.
      beforeEventTarget: event == null
          ? null
          : () => unawaited(EventProvider.instance.select(event.routeKey)),
      // Prizes is a tab of the event page: enter the event.
      onPrizes: () {
        if (event != null) openEvent(context, event);
      },
      onEvent: (idOrSlug) => _openEventByKey(context, idOrSlug),
    );
  }

  /// A listed event opens through the entry gate like a card tap; one not
  /// in the list (yet) opens its page directly, which loads it by key.
  void _openEventByKey(BuildContext context, String idOrSlug) {
    final event = _events.find(idOrSlug);
    if (event != null) {
      openEvent(context, event);
    } else {
      context.push(AppRoutes.event(idOrSlug));
    }
  }

  /// The banner's event, else the featured one (live → soonest upcoming).
  EventModel? _bannerEvent(BannerModel banner) {
    final id = banner.eventId;
    final own = id == null ? null : _events.find(id);
    return own ?? pickFeaturedEvent(_events.events);
  }

  /// Plays the entry gate, then opens [event]'s page under it.
  void openEvent(BuildContext context, EventModel event) =>
      EventEntryGate.enter(context, event: event);

  /// Same gate as [openEvent], then Tickets of [event] over its event page
  /// so back lands there.
  void openTickets(BuildContext context, EventModel event) =>
      EventEntryGate.enter(context, event: event, then: AppRoutes.tickets);

  void openLogin(BuildContext context) =>
      AuthGate.openLogin(context, returnTo: AppRoutes.home);

  // Sorting
  static List<EventModel> _sortedByNextDay(Iterable<EventModel> events) {
    final now = DateTime.now();
    return events.toList()
      ..sort((a, b) => EventModel.compareByNextDay(a, b, now));
  }
}
