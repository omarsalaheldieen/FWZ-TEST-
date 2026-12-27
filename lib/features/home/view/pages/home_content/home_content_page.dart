import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/core/app/providers/activations_provider.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/banner_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/event_themes_provider.dart';
import 'package:fwz/core/app/providers/featured_games_provider.dart';
import 'package:fwz/core/app/providers/leaderboard_provider.dart';
import 'package:fwz/core/app/providers/notification_provider.dart';
import 'package:fwz/core/app/providers/participation_provider.dart';
import 'package:fwz/core/app/providers/quests_provider.dart';
import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/core/app/providers/score_provider.dart';
import 'package:fwz/core/app/providers/settings_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/features/home/model/home_section_flags.dart';
import 'package:fwz/features/home/view/pages/home_content/home_content_view_model.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/activation_discovery_section.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/active_quest_card.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/event_banner_carousel.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/event_ticker.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/featured_games_strip.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/global_leaderboard_section.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/home_footer.dart';
// import 'package:fwz/features/home/view/pages/home_content/widgets/quick_actions_row.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/raffles_section.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/sponsors_section.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Home tab content: provides HomeContentViewModel and wraps the sections in
/// FwzRefreshWrapper.
class HomeContentPage extends StatelessWidget {
  const HomeContentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HomeContentViewModel>(
      create: (_) => HomeContentViewModel(),
      child: const _HomeContentView(),
    );
  }
}

class _HomeContentView extends StatelessWidget {
  const _HomeContentView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeContentViewModel>();
    final ep = context.watch<EventProvider>();
    // GET /settings flags: a disabled module is hidden (not blurred) and
    // skipped on refresh.
    final settings = context.watch<SettingsProvider>();
    final banners = context.watch<BannerProvider>();
    // Guests see the public catalogs; account-only sections become a prompt.
    final signedIn = context.watch<AppStateProvider>().isAuthenticated;

    final isLoading = ep.isLoading || (!ep.hasData && !ep.hasError);
    final content = vm.buildContent(AppLocalizations.of(context)!);
    // Hidden once banners settle empty (or fail), instead of shimmering.
    final showBanners =
        isLoading || banners.isLoading || content.apiBanners.isNotEmpty;

    // Unknown slug or offline on a cold deep link: nothing to show yet.
    if (!ep.hasData && ep.hasError) {
      return _EventLoadError(onRetry: vm.retry);
    }

    return FwzRefreshWrapper(
      // Reloads every provider this page reads, concurrently; disabled
      // modules are skipped. Raffles and user tickets must reload together
      // (the raffle tier lock compares them).
      onRefresh: () => Future.wait([
        EventProvider.instance.refresh(),
        EventThemesProvider.instance.refresh([
          EventProvider.instance.event?.themeId,
        ]),
        BannerProvider.instance.refresh(),
        FeaturedGamesProvider.instance.refresh(),
        SettingsProvider.instance.fetchSettings(force: true),
        // Public, scoped to this event.
        if (settings.activationsEnabled) ActivationsProvider.instance.refresh(),
        if (settings.questsEnabled) QuestsProvider.instance.refresh(),
        if (settings.rafflesEnabled) RafflesProvider.instance.refresh(),
        if (settings.leaderboardEnabled) LeaderboardProvider.instance.reload(),
        if (signedIn) ...[
          UserTicketsProvider.instance.refresh(),
          ParticipationProvider.instance.reload(),
          ScoreProvider.instance.load(),
          NotificationProvider.instance.refreshUnread(),
        ],
      ]),
      child: SingleChildScrollView(
        // FwzRefreshWrapper needs clamping physics; always-scrollable keeps
        // overscroll firing when the content fits on screen.
        physics: const ClampingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8.h),

            // Event ticker
            EventTicker(
              hostingLabel: vm.hostingLabel,
              isLoading: isLoading,
              showLogo: signedIn,
            ),

            SizedBox(height: 14.h),

            // Hero carousel
            if (showBanners) ...[
              EventBannerCarousel(
                apiBanners: content.apiBanners,
                currentIndex: vm.currentBannerIndex,
                controller: vm.bannerPageController,
                onPageChanged: vm.onBannerPageChanged,
                onBannerTap: vm.onBannerTap,
                isLoading: isLoading,
              ),
              SizedBox(height: 26.h),
            ],

            // Featured games (hidden with no games)
            const FeaturedGamesStrip(),

            // // Quick actions
            // QuickActionsRow(
            //   actions: content.quickActions,
            //   onTap: (type) => vm.onQuickAction(type, context),
            //   isLoading: isLoading,
            // ),
            //
            // SizedBox(height: 30.h),

            // Activation discovery
            if (settings.activationsEnabled) ...[
              ActivationDiscoverySection(
                isLoading: false,
                comingSoon: !HomeSectionFlags.activationsLive,
              ),
              SizedBox(height: 30.h),
            ],

            // Active quest
            if (settings.questsEnabled) ...[
              ActiveQuestCard(
                onOpenMapAndQuests: () => vm.onOpenMapAndQuests(context),
                isLoading: isLoading,
                comingSoon: !HomeSectionFlags.activeQuestLive,
              ),
              SizedBox(height: 30.h),
            ],

            // Event leaderboard (public)
            if (settings.leaderboardEnabled) ...[
              GlobalLeaderboardSection(
                isLoading: isLoading,
                comingSoon: !HomeSectionFlags.leaderboardLive,
              ),
              SizedBox(height: 30.h),
            ],

            // Raffles
            // Owns its shimmer and fallback load(), hence isLoading: false.
            if (settings.rafflesEnabled) ...[
              RafflesSection(
                isLoading: false,
                comingSoon: !HomeSectionFlags.rafflesLive,
              ),
              SizedBox(height: 30.h),
            ],

            // Sponsors
            SponsorsSection(sponsors: content.sponsors, isLoading: isLoading),

            // Footer
            if (!isLoading) const HomeFooter(),

            SizedBox(height: 80.h),
          ],
        ),
      ),
    );
  }
}

/// Full-page error when the event could not be loaded at all.
class _EventLoadError extends StatelessWidget {
  final Future<void> Function() onRetry;

  const _EventLoadError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_busy_rounded,
              size: 48.r,
              color: context.eventColors.actionPrimaryBg,
            ),
            SizedBox(height: 16.h),
            Text(
              l10n.eventsHomeErrorTitle,
              textAlign: TextAlign.center,
              style: context.eventText.style(EventTextKind.labelLg),
            ),
            SizedBox(height: 8.h),
            Text(
              l10n.eventsHomeErrorMessage,
              textAlign: TextAlign.center,
              style: context.eventText
                  .style(EventTextKind.bodySm)
                  .copyWith(color: context.eventColors.textSecondary),
            ),
            SizedBox(height: 20.h),
            CustomButton(text: l10n.eventsHomeRetry, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
