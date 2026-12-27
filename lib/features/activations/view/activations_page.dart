import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/layout/event_empty_state.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/core/app/providers/activations_provider.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/features/activations/view/activation_detail_sheet.dart';
import 'package:fwz/features/activations/view/widgets/activation_featured_carousel.dart';
import 'package:fwz/features/activations/view/widgets/activation_grid_card.dart';
import 'package:fwz/features/activations/view/widgets/activation_platform_chips.dart';
import 'package:fwz/features/activations/view/widgets/activation_sort_button.dart';
import 'package:fwz/features/activations/view/widgets/activations_shimmer.dart';
import 'package:fwz/features/activations/view_model/activations_view_model.dart';
import 'package:fwz/features/my_queues/view/my_queues_view.dart';
import 'package:fwz/features/my_queues/view/widgets/my_queues_guest_view.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// All activations: All/My Queues toggle, filters, featured carousel and
/// the full grid. Guests get [MyQueuesGuestView] on the My Queues tab.
class ActivationsPage extends StatefulWidget {
  const ActivationsPage({super.key});

  @override
  State<ActivationsPage> createState() => _ActivationsPageState();
}

class _ActivationsPageState extends State<ActivationsPage> {
  late final ActivationsViewModel _vm;
  late final TextEditingController _searchController;

  // All Activations / My Queues toggle (page state; doesn't touch the VM)
  _ActivationsPageTab _tab = _ActivationsPageTab.all;

  @override
  void initState() {
    super.initState();
    _vm = ActivationsViewModel(provider: context.read<ActivationsProvider>());
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _vm.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: _ActivationsView(
        searchController: _searchController,
        tab: _tab,
        onTabSelected: (t) => setState(() => _tab = t),
      ),
    );
  }
}

enum _ActivationsPageTab { all, myQueues }

class _ActivationsView extends StatelessWidget {
  final TextEditingController searchController;
  final _ActivationsPageTab tab;
  final ValueChanged<_ActivationsPageTab> onTabSelected;
  const _ActivationsView({
    required this.searchController,
    required this.tab,
    required this.onTabSelected,
  });

  void _openDetail(BuildContext context, ActivationModel activation) {
    ActivationDetailSheet.show(context, activationId: activation.id);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ActivationsViewModel>();
    final l10n = AppLocalizations.of(context)!;
    final isMyQueues = tab == _ActivationsPageTab.myQueues;
    final signedIn = context.watch<AppStateProvider>().isAuthenticated;

    return Scaffold(
      backgroundColor: context.eventColors.bgCanvas,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: AppSafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TopBar(),
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 0),
                child: _ActivationsTabToggle(
                  selected: tab,
                  onTabSelected: onTabSelected,
                ),
              ),
              // Same as the event page's Queue tab: guests get the sign-in
              // view (nothing fetched), signed-in users their queues.
              if (isMyQueues)
                Expanded(
                  child: signedIn
                      ? MyQueuesView(
                          // A14: the empty state's action opens the All tab.
                          onBrowseActivations: () =>
                              onTabSelected(_ActivationsPageTab.all),
                        )
                      : const MyQueuesGuestView(),
                )
              else ...[
                SizedBox(height: 12.h),
                SizedBox(
                  height: 48.r,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox(
                            height: 34.h,
                            child: ActivationPlatformChips(
                              platforms: vm.availablePlatforms,
                              selected: vm.selectedPlatform,
                              onSelect: vm.selectPlatform,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(right: 16.w),
                        child: ActivationSortButton(
                          sortField: vm.sortField,
                          winPointsDirection: vm.winPointsDirection,
                          waitQueueDirection: vm.waitQueueDirection,
                          onSelect: vm.applySort,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 5.h),
                Expanded(
                  child: FwzRefreshWrapper(
                    onRefresh: vm.reload,
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: EdgeInsets.only(bottom: 32.h),
                      child: _Body(vm: vm, l10n: l10n, onTap: _openDetail),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// All Activations / My Queues toggle (same look as MyTicketsTabToggle)
class _ActivationsTabToggle extends StatelessWidget {
  final _ActivationsPageTab selected;
  final ValueChanged<_ActivationsPageTab> onTabSelected;
  const _ActivationsTabToggle({
    required this.selected,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: 46.h,
      decoration: BoxDecoration(
        color: context.eventColors.bgSurface,
        borderRadius: context.eventRadii.lg,
        border: Border.all(color: context.eventColors.borderDefault),
      ),
      padding: EdgeInsets.all(3.r),
      child: Row(
        children: [
          _ActivationsTabButton(
            label: l10n.activationsToggleAllActivations,
            isSelected: selected == _ActivationsPageTab.all,
            onTap: () => onTabSelected(_ActivationsPageTab.all),
          ),
          SizedBox(width: 10.w),
          _ActivationsTabButton(
            label: l10n.myQueuesTitle,
            isSelected: selected == _ActivationsPageTab.myQueues,
            onTap: () => onTabSelected(_ActivationsPageTab.myQueues),
          ),
        ],
      ),
    );
  }
}

class _ActivationsTabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _ActivationsTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          height: double.infinity,
          decoration: BoxDecoration(
            color: isSelected
                ? context.eventColors.actionPrimaryBg
                : Colors.transparent,
            borderRadius: context.eventRadii.lg,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.eventText
                .style(EventTextKind.bodyLgMedium)
                .copyWith(
                  color: (isSelected
                      ? context.eventColors.textOnPrimary
                      : context.eventColors.textPrimary),
                ),
          ),
        ),
      ),
    );
  }
}

// Top bar
class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 35.r,
              height: 35.r,
              decoration: BoxDecoration(
                borderRadius: context.eventRadii.full,
                border: Border.all(
                  color: context.eventColors.borderStrong,
                  width: 1.5,
                ),
              ),
              child: PhosphorIcon(
                PhosphorIconsBold.arrowLeft,
                size: 20.r,
                color: context.eventColors.textSecondary,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            l10n.activationsPageTitle,
            style: context.eventText
                .style(EventTextKind.displayMd)
                .copyWith(color: context.eventColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

// Search field
class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _SearchField({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final subText = context.eventColors.textSecondary;
    final surface = context.eventColors.bgSurfaceRaised;
    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: context.eventColors.borderDefault),
        borderRadius: context.eventRadii.md,
      ),
      child: Row(
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.magnifyingGlass,
            size: 20.r,
            color: subText,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: context.eventText.style(EventTextKind.bodyMd),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: l10n.activationsSearchHint,
                hintStyle: context.eventText
                    .style(EventTextKind.bodyMd)
                    .copyWith(color: subText),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Body: shimmer / error / empty / content
class _Body extends StatelessWidget {
  final ActivationsViewModel vm;
  final AppLocalizations l10n;
  final void Function(BuildContext, ActivationModel) onTap;

  const _Body({required this.vm, required this.l10n, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (vm.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: ActivationsListShimmer(),
      );
    }

    if (vm.hasError) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: _ErrorState(message: vm.errorMessage, onRetry: vm.reload),
      );
    }

    if (vm.isEmpty) {
      return Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        child: const _EmptyState(),
      );
    }

    final featured = vm.featured;
    final all = vm.all;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (featured.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _SectionLabel(l10n.activationsSectionFeatured),
          ),
          SizedBox(height: 10.h),
          ActivationFeaturedCarousel(
            featured: featured,
            onTap: (a) => onTap(context, a),
          ),
          SizedBox(height: 24.h),
        ],
        if (all.isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionLabel(l10n.activationsSectionAll),
                SizedBox(height: 10.h),
                _Grid(activations: all, onTap: (a) => onTap(context, a)),
              ],
            ),
          ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.eventText
          .style(EventTextKind.bodyMd)
          .copyWith(color: context.eventColors.textSecondary),
    );
  }
}

// Responsive grid: the column count follows the real width (cards at least
// _minCardWidth wide), not fixed breakpoints.
class _Grid extends StatelessWidget {
  final List<ActivationModel> activations;
  final ValueChanged<ActivationModel> onTap;

  const _Grid({required this.activations, required this.onTap});

  // 160 is just under the design's ~173 card; columns clamp to 2–6.
  static const double _minCardWidth = 160;
  static const int _minColumns = 2;
  static const int _maxColumns = 6;

  int _columnsFor(double availableWidth) {
    final gap = 12.w;
    // n cards + (n-1) gaps must fit: n*(_minCardWidth+gap) - gap <= width.
    final n = ((availableWidth + gap) / (_minCardWidth + gap)).floor();
    return n.clamp(_minColumns, _maxColumns);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnsFor(constraints.maxWidth);
        final rows = <Widget>[];
        for (var i = 0; i < activations.length; i += columns) {
          final rowChildren = <Widget>[];
          for (var col = 0; col < columns; col++) {
            final index = i + col;
            if (col > 0) rowChildren.add(SizedBox(width: 12.w));
            rowChildren.add(
              Expanded(
                child: index < activations.length
                    ? ActivationGridCard(
                        activation: activations[index],
                        onTap: () => onTap(activations[index]),
                      )
                    : const SizedBox.shrink(),
              ),
            );
          }
          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: rowChildren,
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

// Empty state
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EventEmptyState(
      icon: PhosphorIconsRegular.gameController,
      title: l10n.activationsEmptyTitle,
      body: l10n.activationsEmptyBody,
    );
  }
}

// Error state
class _ErrorState extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 48.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            PhosphorIconsRegular.warningCircle,
            size: 56.sp,
            color: context.eventColors.statusDangerFg,
          ),
          SizedBox(height: 12.h),
          Text(
            l10n.activationsErrorTitle,
            textAlign: TextAlign.center,
            style: context.eventText.style(EventTextKind.bodyMd),
          ),
          if (message != null) ...[
            SizedBox(height: 4.h),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: context.eventText
                  .style(EventTextKind.bodySm)
                  .copyWith(color: context.eventColors.textSecondary),
            ),
          ],
          SizedBox(height: 16.h),
          SizedBox(
            width: 140.w,
            child: CustomButton(
              text: l10n.activationsRetry,
              onPressed: onRetry,
            ),
          ),
        ],
      ),
    );
  }
}
