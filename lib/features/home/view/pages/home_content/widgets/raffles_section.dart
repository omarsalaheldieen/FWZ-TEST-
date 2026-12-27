import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/eligibility/settle_once_mixin.dart';
import 'package:fwz/core/eligibility/ticket_eligibility_load_gate.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/model/home_section_flags.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/coming_soon_blur.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/home_section_title.dart';
import 'package:fwz/features/raffles/model/raffle_display.dart';
import 'package:fwz/features/raffles/view/raffle_detail_sheet.dart';
import 'package:fwz/features/raffles/view/widgets/raffle_card.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Home raffles strip: the raffles the user hasn't entered (inactive ones
/// dimmed), plus "View All"; a card opens its detail sheet.
class RafflesSection extends StatefulWidget {
  final bool isLoading;

  /// Renders the section blurred with a "Coming Soon" badge (ComingSoonBlur).
  final bool comingSoon;

  const RafflesSection({
    super.key,
    this.isLoading = false,
    this.comingSoon = !HomeSectionFlags.rafflesLive,
  });

  @override
  State<RafflesSection> createState() => _RafflesSectionState();
}

class _RafflesSectionState extends State<RafflesSection>
    with SettleOnceStateMixin {
  @override
  void initState() {
    super.initState();
    // Fallback loads, once per mount (initState, not build, so a sign-out
    // rebuild can't re-trigger them); no-ops if bootstrap already loaded.
    if (!widget.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<RafflesProvider>().load();
        context.read<UserTicketsProvider>().load();
      });
    }
    // Feed SettleOnceStateMixin; context.watch() still drives the rebuilds.
    RafflesProvider.instance.addListener(handleWatchedProviderChange);
    UserTicketsProvider.instance.addListener(handleWatchedProviderChange);
  }

  @override
  void dispose() {
    RafflesProvider.instance.removeListener(handleWatchedProviderChange);
    UserTicketsProvider.instance.removeListener(handleWatchedProviderChange);
    super.dispose();
  }

  /// Section loading state; reads the singletons so the settle listener can
  /// use it without a BuildContext.
  @override
  bool computeIsLoading() => TicketEligibilityLoadGate.isSettling(
    catalogIsLoading: RafflesProvider.instance.isLoading,
    catalogHasData: RafflesProvider.instance.hasData,
    catalogHasError: RafflesProvider.instance.hasError,
    externalLoading: widget.isLoading,
  );

  @override
  void onSettled() => logRaffleEligibilitySummary('[RaffleEligibility:Home]');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rafflesProvider = context.watch<RafflesProvider>();
    // Watched only to rebuild on ticket changes; computeIsLoading() reads it.
    context.watch<UserTicketsProvider>();

    // Waits for both raffles and tickets so cards never flash unlocked then
    // locked.
    final sectionLoading = computeIsLoading();

    // Raffles the user hasn't entered, inactive ones included, in the shared
    // display order (not the All tab's bucket order).
    final raffles = rafflesProvider.availableRaffles;
    final ordered = orderRafflesForDisplay(raffles);
    final comingSoon = widget.comingSoon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: l10n.homeRafflesTitle,
          loading: sectionLoading,
          viewAllLabel: l10n.rafflesViewAll,
          onViewAll: ordered.isNotEmpty && !comingSoon
              ? () => context.push(AppRoutes.raffles)
              : null,
        ),
        SizedBox(height: 14.h),

        if (sectionLoading)
          // Same layout as the real strip, so it can't overflow.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                for (var i = 0; i < 2; i++) ...[
                  ShimmerBox(
                    width: RaffleCard.width.w,
                    height: 249.h,
                    borderRadius: context.eventRadius.xl,
                  ),
                  SizedBox(width: 14.w),
                ],
              ],
            ),
          )
        else if (ordered.isEmpty)
          // Empty catalog: four blank cards, always blurred with "Coming Soon".
          ComingSoonBlur(
            live: false,
            sigma: 25,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    const _PlaceholderRaffleCard(),
                    SizedBox(width: 14.w),
                  ],
                ],
              ),
            ),
          )
        else
          ComingSoonBlur(
            live: !comingSoon,
            sigma: 4,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  for (final raffle in ordered) ...[
                    RaffleCard(
                      raffle: raffle,
                      onTap: () =>
                          RaffleDetailSheet.show(context, raffleId: raffle.id),
                    ),
                    SizedBox(width: 14.w),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// Fake raffle card for the empty state (no tap); blurred by its caller.
class _PlaceholderRaffleCard extends StatelessWidget {
  const _PlaceholderRaffleCard();

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    return Container(
      width: RaffleCard.width.w,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: p.borderSubtle, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Art block (RaffleCard's no-image fallback)
          SizedBox(
            height: 120.h,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: p.artGradient,
                ),
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsRegular.gift,
                  size: 44.r,
                  color: MediaColors.text.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(15.w, 14.h, 15.w, 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fake title
                Text(
                  'Raffle',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.eventText.style(EventTextKind.titleLg).copyWith(color: p.textPrimary),
                ),
                SizedBox(height: 5.h),
                // Fake CTA bar, unlabeled (no real state to claim)
                Container(
                  height: 42.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: p.textPrimary.withValues(alpha: 0.08),
                    borderRadius: context.eventRadii.md,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
