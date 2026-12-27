import 'package:fwz/core/app/providers/banner_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/featured_games_provider.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/banner_action_router.dart';
import 'package:fwz/data/models/banner/banner_model.dart';
import 'package:fwz/features/home/model/home_content_model.dart';
import 'package:fwz/features/home/model/home_model.dart';
import 'package:fwz/features/home/view_model/home_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Home content state: reads EventProvider, loads banners and featured games
/// (owns no event data) and routes banner taps.
class HomeContentViewModel extends ChangeNotifier {
  // Banner carousel
  int _currentBannerIndex = 0;
  int get currentBannerIndex => _currentBannerIndex;

  late final PageController bannerPageController;

  HomeContentViewModel() {
    // viewportFraction < 1 so neighboring banners peek in from both edges.
    bannerPageController = PageController(viewportFraction: 0.92);
    // The event itself is selected by HomePage (EventProvider.select).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BannerProvider.instance.load();
      FeaturedGamesProvider.instance.load();
    });
  }

  // EventProvider state
  bool get isLoading => EventProvider.instance.isLoading;
  bool get hasError => EventProvider.instance.hasError;
  String? get errorMessage => EventProvider.instance.errorMessage;

  /// Hosted-event label for the EventTicker ("Now hosting: {event}").
  /// Null while EventProvider has no data yet.
  String? get hostingLabel => EventProvider.instance.event?.title;

  HomeContentModel buildContent(AppLocalizations l10n) {
    final ep = EventProvider.instance;

    if (!ep.hasData) return HomeContentModel.empty();

    final sponsors = ep.sponsors;

    final sponsorDisplayList = sponsors
        .map(
          (s) => Sponsor(
            id: s.id,
            name: s.name,
            // Colored logos; AppNetworkImage resolves the relative paths.
            logoDarkUrl: s.logoColoredDark,
            logoLightUrl: s.logoColoredLight,
          ),
        )
        .toList();

    return HomeContentModel(
      // Empty until BannerProvider loads (the carousel shows its shimmer).
      apiBanners: BannerProvider.instance.banners,
      // Map and Agenda only
      quickActions: [
        QuickAction(type: QuickActionType.map, label: l10n.homeActionMap),
        QuickAction(type: QuickActionType.agenda, label: l10n.homeActionAgenda),
      ],
      activations: const [],
      activeQuest: null,
      leaderboard: const LeaderboardData(
        topThree: [],
        rest: [],
        updatedAgo: '',
      ),
      sponsors: sponsorDisplayList,
    );
  }

  // Banner paging
  void onBannerPageChanged(int index) {
    _currentBannerIndex = index;
    notifyListeners();
  }

  // Navigation
  /// Opens Tickets for the current event (TicketsViewModel reads
  /// EventProvider); public, the cart asks guests to log in.
  void onBuyTickets(BuildContext context) {
    context.push(AppRoutes.tickets);
  }

  void onQuickAction(QuickActionType type, BuildContext context) {
    // Only Map has a destination; Agenda and Shop are unbuilt no-ops.
    switch (type) {
      case QuickActionType.map:
        context.push(AppRoutes.venueMap);
        return;
      case QuickActionType.agenda:
      case QuickActionType.shop:
        return;
    }
  }

  void onSeeAllActivations() {
    // Unused; the section pushes AppRoutes.activations itself.
  }

  void onOpenMapAndQuests(BuildContext context) {
    // Opens Quests (name kept to match ActiveQuestCard's prop).
    context.push(AppRoutes.quests);
  }

  // Banner tap routing
  /// Routes a tapped banner (shared BannerActionRouter); no-op when not
  /// actionable.
  Future<void> onBannerTap(BuildContext context, BannerModel banner) =>
      BannerActionRouter.open(
        context,
        banner,
        onPrizes: () => _switchToPrizesTab(context),
        onEvent: (idOrSlug) => _openEvent(context, idOrSlug),
      );

  /// An EVENT banner: stays put for this event, otherwise switches to the
  /// target's page (back returns to the events home).
  void _openEvent(BuildContext context, String idOrSlug) {
    final current = EventProvider.instance.event;
    if (current != null &&
        (current.id == idOrSlug || current.slug == idOrSlug)) {
      return;
    }
    context.go(AppRoutes.event(idOrSlug));
  }

  /// Prizes is a Home tab (HomeTab.quests), not a route, so this switches tabs
  /// via HomeViewModel.
  void _switchToPrizesTab(BuildContext context) {
    context.read<HomeViewModel>().selectTab(HomeTab.quests);
  }

  Future<void> retry() => EventProvider.instance.refresh();

  @override
  void dispose() {
    bannerPageController.dispose();
    super.dispose();
  }
}
