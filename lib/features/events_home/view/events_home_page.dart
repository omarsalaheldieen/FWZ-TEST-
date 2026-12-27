import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/events_provider.dart';
import 'package:fwz/core/app/providers/settings_provider.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/theme/app_theme.dart';
import 'package:fwz/core/theme/app_theme_scope.dart';
import 'package:fwz/features/events_home/model/events_home_static.dart';
import 'package:fwz/features/events_home/model/events_home_tab.dart';
import 'package:fwz/features/events_home/view/widgets/events_hero_carousel.dart';
import 'package:fwz/features/events_home/view/widgets/events_home_bottom_bar.dart';
import 'package:fwz/features/events_home/view/widgets/events_home_header.dart';
import 'package:fwz/features/events_home/view/widgets/events_home_states.dart';
import 'package:fwz/features/events_home/view/widgets/follow_us_section.dart';
import 'package:fwz/features/events_home/view/widgets/live_now_card.dart';
import 'package:fwz/features/events_home/view/widgets/our_events_accordion.dart';
import 'package:fwz/features/events_home/view/widgets/upcoming_events_section.dart';
import 'package:fwz/features/events_home/view_model/events_home_view_model.dart';
import 'package:fwz/features/games/view/widgets/shake_well_card.dart';
import 'package:fwz/features/home/view/pages/profile/profile_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Public landing page: featured, live and upcoming events, brands, socials
/// and the game. Bottom bar: Home and More.
class EventsHomePage extends StatelessWidget {
  const EventsHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<EventsHomeViewModel>(
      create: (_) => EventsHomeViewModel(),
      // FWZ for the page, its More tab and every sheet opened from it.
      child: const AppThemeScope(
        theme: AppThemeChoice.fwz(),
        child: _EventsHomeView(),
      ),
    );
  }
}

class _EventsHomeView extends StatelessWidget {
  const _EventsHomeView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EventsHomeViewModel>();
    context.watch<EventsProvider>();
    final appState = context.watch<AppStateProvider>();
    final signedIn = appState.isAuthenticated;
    final palette = FwzPalette.of(context);

    final onHome = vm.currentTab == EventsHomeTab.home;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: palette.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      // Back on the More tab returns to Home instead of leaving the app.
      child: PopScope(
        canPop: onHome,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) vm.selectTab(EventsHomeTab.home);
        },
        child: Scaffold(
          backgroundColor: palette.bg,
          body: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: vm.currentTab.index,
              children: [
                Column(
                  children: [
                    EventsHomeHeader(
                      signedIn: signedIn,
                      restoring: appState.isRestoringSession,
                      onLogin: () => vm.openLogin(context),
                    ),
                    Expanded(
                      child: FwzRefreshWrapper(
                        color: FwzColors.green,
                        onRefresh: vm.refresh,
                        child: SingleChildScrollView(
                          // FwzRefreshWrapper needs clamping physics.
                          physics: const ClampingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 56.h),
                          child: _Sections(vm: vm),
                        ),
                      ),
                    ),
                  ],
                ),
                // Built on first visit, then kept alive.
                vm.hasVisitedMore
                    ? ProfilePage(
                        bindRefresh: vm.bindMoreRefresh,
                        showBackToFwz: false,
                        showTickets: false,
                      )
                    : const SizedBox.shrink(),
              ],
            ),
          ),
          bottomNavigationBar: EventsHomeBottomBar(
            currentTab: vm.currentTab,
            onSelect: vm.selectTab,
          ),
        ),
      ),
    );
  }
}

class _Sections extends StatelessWidget {
  final EventsHomeViewModel vm;

  const _Sections({required this.vm});

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: 28.h);
    final hero = vm.heroBanners;
    final live = vm.liveEvents;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hero: global banners, independent of the events request (shown
        // with no events or an events error; hidden when there are none).
        if (vm.isHeroLoading) ...[
          const EventsHeroSkeleton(),
          gap,
        ] else if (hero.isNotEmpty) ...[
          EventsHeroCarousel(
            banners: hero,
            canOpen: vm.canOpenBanner,
            onOpen: (b) => vm.openBanner(context, b),
          ),
          gap,
        ],
        // Event sections: their own loading / error / empty states.
        if (vm.isLoading)
          const EventsHomeSkeleton()
        else if (vm.hasError)
          EventsHomeMessage.error(context, error: vm.error, onRetry: vm.refresh)
        else if (vm.isEmpty)
          EventsHomeMessage.empty(context)
        else ...[
          // Live now: published ongoing events
          for (final event in live) ...[
            LiveNowCard(
              event: event,
              onTap: () => vm.openEvent(context, event),
            ),
            gap,
          ],
          UpcomingEventsSection(
            events: vm.visibleUpcoming,
            canExpand: vm.canExpandUpcoming,
            expanded: vm.showAllUpcoming,
            onToggle: vm.toggleUpcoming,
            onOpen: (e) => vm.openEvent(context, e),
            onGetTickets: (e) => vm.openTickets(context, e),
          ),
        ],
        gap,
        OurEventsAccordion(
          brands: EventsHomeStatic.brands,
          openIndex: vm.openBrand,
          onToggle: vm.toggleBrand,
        ),
        gap,
        const FollowUsSection(links: EventsHomeStatic.socials),
        if (context.watch<SettingsProvider>().gamesEnabled) ...[
          gap,
          const ShakeWellCard(),
        ],
      ],
    );
  }
}
