import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/layout/event_empty_state.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_cart_fab.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_filter_tabs.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_hero_section.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_tier_section.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_top_nav.dart';
import 'package:fwz/features/tickets/view_model/tickets_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Tickets browse page: top nav, hero, By Type / By Day toggle and the tier
/// list, with a cart FAB.
class TicketsPage extends StatelessWidget {
  const TicketsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TicketsViewModel>(
      create: (ctx) => TicketsViewModel(
        eventProvider: ctx.read<EventProvider>(),
        ticketsProvider: ctx.read<TicketsProvider>(),
        cartProvider: ctx.read<CartProvider>(),
        appStateProvider: ctx.read<AppStateProvider>(),
      ),
      child: const _TicketsView(),
    );
  }
}

/// Owns the scroll, search and hero-gone state.
class _TicketsView extends StatefulWidget {
  const _TicketsView();

  @override
  State<_TicketsView> createState() => _TicketsViewState();
}

class _TicketsViewState extends State<_TicketsView> {
  late final ScrollController _scrollController;
  late final ValueNotifier<bool> _heroGone;
  late final TextEditingController _searchController;
  static const double _heroGoneOffset = 100;

  /// Unused: set on TicketHeroSection but never read (the crossfade uses the
  /// fixed [_heroGoneOffset]).
  final GlobalKey _heroKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _heroGone = ValueNotifier(false);
    _searchController = TextEditingController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final gone = _scrollController.offset > _heroGoneOffset;
    if (gone != _heroGone.value) {
      _heroGone.value = gone;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _heroGone.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Empty-state "Clear filters": drops every filter and the search text,
  /// so the field and the view model stay in sync.
  void _clearFilters() {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    context.read<TicketsViewModel>().resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TicketsViewModel>();
    context.watch<TicketsProvider>();
    context.watch<EventProvider>();
    context.watch<CartProvider>();

    final isLoading = vm.isLoading;
    final model = vm.buildModel();
    final filteredTiers = vm.filteredTiers(model);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.eventColors.bgCanvas,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: AppSafeArea(
          top: true,
          child: Column(
            children: [
              // Top nav (back, search or event info, filter), above the
              // refresh area so the pull indicator comes out under it
              TicketTopNav(
                heroGone: _heroGone,
                model: model,
                vm: vm,
                isDark: isDark,
                searchController: _searchController,
                isFilterActive: vm.isFilterActive,
              ),
              Expanded(
                child: FwzRefreshWrapper(
                  onRefresh: context.read<TicketsViewModel>().refresh,
                  child: CustomScrollView(
                    controller: _scrollController,
                    // Clamping (never bouncing) + always scrollable so a
                    // short list can still be pulled
                    physics: const ClampingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    slivers: [
                      // Hero section (scrolls away)
                      SliverToBoxAdapter(
                        child: TicketHeroSection(
                          key: _heroKey,
                          model: model,
                          isDark: isDark,
                        ),
                      ),

                      // Pinned By Type / By Day toggle
                      if (isLoading || model.tiers.isNotEmpty)
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: TicketViewModeToggleDelegate(
                            vm: vm,
                            // Captured, not re-read from vm
                            viewMode: vm.viewMode,
                            isDark: isDark,
                          ),
                        ),

                      // "Choose Your Ticket" header
                      if (isLoading || model.tiers.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 5.h, 16.w, 5.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  l10n.ticketsChooseTitle,
                                  style: context.eventText.style(EventTextKind.displaySm),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  l10n.ticketsChooseSubtitle,
                                  textAlign: TextAlign.center,
                                  style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // Content: shimmer, empty state or tier list
                      if (isLoading)
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              const _TierShimmer(),
                              const _TierShimmer(),
                              const _TierShimmer(),
                              SizedBox(height: 16.h),
                            ],
                          ),
                        )
                      else if (filteredTiers.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                            // T9: nothing matches the filters, or no tiers
                            // on sale at all (no way out, so no action)
                            child: model.tiers.isEmpty
                                ? EventEmptyState(
                                    icon: PhosphorIconsRegular.ticket,
                                    title: l10n.ticketsEmptyTitle,
                                    body: l10n.ticketsEmptyBody,
                                  )
                                : EventEmptyState(
                                    icon: PhosphorIconsRegular.ticket,
                                    title: l10n.ticketsEmptyFiltered,
                                    body: l10n.ticketsEmptyFilteredBody,
                                    actionLabel: l10n.ticketsClearFilters,
                                    onAction: _clearFilters,
                                  ),
                          ),
                        )
                      else
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, i) => TicketTierSectionWidget(
                              tier: filteredTiers[i],
                              vm: vm,
                              isDark: isDark,
                            ),
                            childCount: filteredTiers.length,
                          ),
                        ),

                      // Clearance for the cart FAB (AppSafeArea adds the
                      // system inset)
                      SliverToBoxAdapter(child: SizedBox(height: 60.h)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: vm.cartCount > 0
          ? TicketCartFab(count: vm.cartCount, isDark: isDark)
          : null,
    );
  }
}

/// Tier loading shimmer in the horizontal card layout.
class _TierShimmer extends StatelessWidget {
  const _TierShimmer();

  @override
  Widget build(BuildContext context) {
    final t = context.eventColors;
    final bgSubdued = t.bgSurface;
    final borderColor = t.borderDefault;
    final cardBg = t.bgSurfaceRaised;
    final cardBorder = t.borderDefault;
    final r = context.eventRadius;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: Container(
        decoration: BoxDecoration(
          color: bgSubdued,
          border: Border.all(color: borderColor),
          borderRadius: context.eventRadii.xxxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tier header shimmer
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  ShimmerBox(width: 36, height: 36, borderRadius: r.sm),
                  SizedBox(width: 8.w),
                  ShimmerBox(width: 160, height: 26, borderRadius: r.sm),
                  const Spacer(),
                  ShimmerBox(width: 20, height: 20, borderRadius: r.sm),
                ],
              ),
            ),
            // Description + perks shimmer
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(
                    width: double.infinity,
                    height: 14,
                    borderRadius: r.sm,
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      ShimmerBox(width: 90, height: 30, borderRadius: r.sm),
                      SizedBox(width: 8.w),
                      ShimmerBox(width: 110, height: 30, borderRadius: r.sm),
                    ],
                  ),
                ],
              ),
            ),
            // Card shimmer (radius 24, 100×100 image)
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
              child: Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  border: Border.all(color: cardBorder, width: 1),
                  borderRadius: context.eventRadii.xxl,
                ),
                clipBehavior: Clip.hardEdge,
                child: Padding(
                  padding: EdgeInsets.all(8.r),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: 100×100 image box
                      ShimmerBox(width: 100, height: 100, borderRadius: r.md),
                      SizedBox(width: 8.w),
                      // Right: content (min size avoids unbounded height)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(height: 4.h),
                            ShimmerBox(
                              width: double.infinity,
                              height: 15,
                              borderRadius: r.sm,
                            ),
                            SizedBox(height: 5.h),
                            ShimmerBox(width: 110, height: 11, borderRadius: r.sm),
                            SizedBox(height: 5.h),
                            ShimmerBox(width: 80, height: 14, borderRadius: r.sm),
                            SizedBox(height: 14.h),
                            Row(
                              children: [
                                Expanded(
                                  child: ShimmerBox(
                                    width: double.infinity,
                                    height: 32,
                                    borderRadius: r.md,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: ShimmerBox(
                                    width: double.infinity,
                                    height: 32,
                                    borderRadius: r.md,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
