import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/app/providers/activations_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/eligibility/settle_once_mixin.dart';
import 'package:fwz/core/eligibility/ticket_eligibility_load_gate.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/features/activations/model/activation_eligibility.dart';
import 'package:fwz/features/activations/view/activation_detail_sheet.dart';
import 'package:fwz/features/home/model/home_section_flags.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/activation_discovery_card.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/coming_soon_blur.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/home_section_title.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Home Activation Discovery: title, "View All" and a horizontal scroll of
/// activation cards (a two-row grid when there are more than three).
class ActivationDiscoverySection extends StatefulWidget {
  final bool isLoading;

  /// Renders the section blurred with a "Coming Soon" badge (ComingSoonBlur).
  final bool comingSoon;

  const ActivationDiscoverySection({
    super.key,
    this.isLoading = false,
    this.comingSoon = !HomeSectionFlags.activationsLive,
  });

  @override
  State<ActivationDiscoverySection> createState() =>
      _ActivationDiscoverySectionState();
}

class _ActivationDiscoverySectionState extends State<ActivationDiscoverySection>
    with SettleOnceStateMixin {
  @override
  void initState() {
    super.initState();
    // Fallback loads, once per mount; active queues are restored by
    // EventScope and startSessionLoads.
    if (!widget.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<ActivationsProvider>().load();
        context.read<UserTicketsProvider>().load();
      });
    }
    // Feed SettleOnceStateMixin; context.watch() still drives the rebuilds.
    ActivationsProvider.instance.addListener(handleWatchedProviderChange);
    UserTicketsProvider.instance.addListener(handleWatchedProviderChange);
  }

  @override
  void dispose() {
    ActivationsProvider.instance.removeListener(handleWatchedProviderChange);
    UserTicketsProvider.instance.removeListener(handleWatchedProviderChange);
    super.dispose();
  }

  /// Section loading state; reads the singletons so the settle listener can
  /// use it without a BuildContext.
  @override
  bool computeIsLoading() => TicketEligibilityLoadGate.isSettling(
    catalogIsLoading: ActivationsProvider.instance.isLoading,
    catalogHasData: ActivationsProvider.instance.hasData,
    catalogHasError: ActivationsProvider.instance.hasError,
    externalLoading: widget.isLoading,
  );

  @override
  void onSettled() => _logEligibilitySummary();

  /// Logs one eligibility line per activation, once per settle.
  void _logEligibilitySummary() {
    final activations = ActivationsProvider.instance.activations;
    if (activations.isEmpty) return;
    final userTickets = UserTicketsProvider.instance;
    final owned = userTickets.usedTicketTypeLabelsToday;
    for (final a in activations) {
      final locked = a.isLockedFor(userTickets);
      log.info(
        '[ActivationEligibility:Home] "${a.name}" requires '
        '${a.ticketTypes.map((t) => '${t.title}/${t.id}').toList()}, '
        'user owns today $owned → locked=$locked',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activationsProvider = context.watch<ActivationsProvider>();
    // Watched only to rebuild on ticket changes; computeIsLoading() reads it.
    context.watch<UserTicketsProvider>();

    // Waits for both activations and tickets so cards never flash unlocked
    // then locked. Participation isn't watched here; each Join pill does.
    final sectionLoading = computeIsLoading();
    final activations = activationsProvider.activations;
    final comingSoon = widget.comingSoon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: l10n.homeActivationTitle,
          loading: sectionLoading,
          viewAllLabel: l10n.homeActivationViewAll,
          onViewAll: activations.isNotEmpty && !comingSoon
              ? () => context.push(AppRoutes.activations)
              : null,
        ),
        SizedBox(height: 14.h),
        if (sectionLoading)
          // Same 3x2 column layout as the real grid, so it can't overflow.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  Column(
                    children: [
                      ShimmerBox(
                        width: ActivationDiscoveryCard.width.w,
                        height: ActivationDiscoveryCard.height.h,
                        borderRadius: context.eventRadius.xl,
                      ),
                      SizedBox(height: 10.h),
                      ShimmerBox(
                        width: ActivationDiscoveryCard.width.w,
                        height: ActivationDiscoveryCard.height.h,
                        borderRadius: context.eventRadius.xl,
                      ),
                    ],
                  ),
                  SizedBox(width: 10.w),
                ],
              ],
            ),
          )
        else if (activations.isEmpty)
          // Empty catalog: six blank cards, always blurred with "Coming Soon".
          ComingSoonBlur(
            live: false,
            sigma: 25,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  for (var col = 0; col < 3; col++) ...[
                    Column(
                      children: const [
                        _PlaceholderDiscoveryCard(),
                        SizedBox(height: 10),
                        _PlaceholderDiscoveryCard(),
                      ],
                    ),
                    SizedBox(width: 10.w),
                  ],
                ],
              ),
            ),
          )
        else if (activations.length == 1)
          // One activation: a single card, no empty bottom slot.
          ComingSoonBlur(
            live: !comingSoon,
            sigma: 7,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ActivationDiscoveryCard(
                  activation: activations[0],
                  onTap: () => ActivationDetailSheet.show(
                    context,
                    activationId: activations[0].id,
                  ),
                ),
              ),
            ),
          )
        else if (activations.length <= 3)
          // Two or three: one row, no grid.
          ComingSoonBlur(
            live: !comingSoon,
            sigma: 7,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  for (final activation in activations) ...[
                    ActivationDiscoveryCard(
                      activation: activation,
                      onTap: () => ActivationDetailSheet.show(
                        context,
                        activationId: activation.id,
                      ),
                    ),
                    SizedBox(width: 10.w),
                  ],
                ],
              ),
            ),
          )
        else
          ComingSoonBlur(
            live: !comingSoon,
            sigma: 7,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  // More than three: two-row column pairs scrolling
                  // together; an odd last column keeps its bottom slot.
                  for (final column in _columnsOf(activations)) ...[
                    Column(
                      children: [
                        ActivationDiscoveryCard(
                          activation: column[0],
                          onTap: () => ActivationDetailSheet.show(
                            context,
                            activationId: column[0].id,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        if (column.length > 1)
                          ActivationDiscoveryCard(
                            activation: column[1],
                            onTap: () => ActivationDetailSheet.show(
                              context,
                              activationId: column[1].id,
                            ),
                          )
                        else
                          SizedBox(height: ActivationDiscoveryCard.height.h),
                      ],
                    ),
                    SizedBox(width: 10.w),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Chunks activations into [top, bottom] column pairs; the last may hold one.
  static List<List<ActivationModel>> _columnsOf(
    List<ActivationModel> activations,
  ) {
    final columns = <List<ActivationModel>>[];
    for (var i = 0; i < activations.length; i += 2) {
      final end = (i + 2 <= activations.length) ? i + 2 : i + 1;
      columns.add(activations.sublist(i, end));
    }
    return columns;
  }
}

// Fake activation card for the empty state (no photo, no tap); blurred by
// its caller.
class _PlaceholderDiscoveryCard extends StatelessWidget {
  const _PlaceholderDiscoveryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ActivationDiscoveryCard.width.w,
      height: ActivationDiscoveryCard.height.h,
      decoration: BoxDecoration(
        borderRadius: context.eventRadii.xl,
        color: context.eventColors.borderDefault,
      ),
      // Same 1px inset border as the real card.
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            context.eventRadii.value(EventRadiusToken.xl) - 1,
          ),
          child: ColoredBox(
            color: context.eventColors.bgSurface,
            child: Padding(
              padding: EdgeInsets.all(8.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  // Fake title
                  Text(
                    'Activation',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.eventText
                        .style(EventTextKind.labelLg)
                        .copyWith(color: context.eventColors.textPrimary),
                  ),
                  SizedBox(height: 6.h),
                  // Fake platform and win points
                  Row(
                    children: [
                      PhosphorIcon(
                        PhosphorIconsFill.gameController,
                        size: 11.r,
                        color: context.eventColors.actionPrimaryBg,
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        'PC',
                        style: context.eventText
                            .style(EventTextKind.badge)
                            .copyWith(color: context.eventColors.textSecondary),
                      ),
                      SizedBox(width: 8.w),
                      PhosphorIcon(
                        PhosphorIconsFill.lightning,
                        size: 11.r,
                        color: context.eventColors.actionPrimaryBg,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        '100',
                        style: context.eventText
                            .style(EventTextKind.badge)
                            .copyWith(color: context.eventColors.textSecondary),
                      ),
                      const Spacer(),
                      // Fake Join circle (not tappable)
                      Container(
                        width: 24.r,
                        height: 24.r,
                        decoration: BoxDecoration(
                          borderRadius: context.eventRadii.full,
                          color: context.eventColors.actionPrimaryBg,
                        ),
                        child: Center(
                          child: PhosphorIcon(
                            PhosphorIconsBold.signIn,
                            size: 13.r,
                            color: context.eventColors.textOnPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
