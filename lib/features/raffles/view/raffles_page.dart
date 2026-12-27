import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/layout/event_empty_state.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/raffles/view/raffle_detail_sheet.dart';
import 'package:fwz/features/raffles/view/widgets/raffle_row_card.dart';
import 'package:fwz/features/raffles/view/widgets/raffles_toggle.dart';
import 'package:fwz/features/raffles/view_model/raffles_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Raffles page: Scan pill, All/My toggle (one fetch, local filters) and
/// row cards. Refresh reloads raffles and tickets together.
class RafflesPage extends StatefulWidget {
  const RafflesPage({super.key});

  @override
  State<RafflesPage> createState() => _RafflesPageState();
}

class _RafflesPageState extends State<RafflesPage> {
  late final RafflesViewModel _vm;

  // Local UI state; switching tabs doesn't touch the fetch
  RafflesTab _tab = RafflesTab.all;

  @override
  void initState() {
    super.initState();
    _vm = RafflesViewModel();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: _RafflesView(
        tab: _tab,
        onTabSelected: (t) => setState(() => _tab = t),
      ),
    );
  }
}

class _RafflesView extends StatelessWidget {
  final RafflesTab tab;
  final ValueChanged<RafflesTab> onTabSelected;

  const _RafflesView({required this.tab, required this.onTabSelected});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<RafflesViewModel>();

    final visible = tab == RafflesTab.all ? vm.all : vm.mine;

    return Scaffold(
      backgroundColor: context.eventColors.bgCanvas,
      body: AppSafeArea(
        child: Column(
          children: [
            // Header: back, title and the Scan pill (hidden when no
            // raffle accepts QR: the scanner would be a dead end)
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
              child: Row(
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
                  Expanded(
                    child: Text(
                      l10n.rafflesPageTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.eventText
                          .style(EventTextKind.displayMd)
                          .copyWith(color: context.eventColors.textPrimary),
                    ),
                  ),
                  if (!vm.isLoading && vm.anyQrRaffle) ...[
                    SizedBox(width: 8.w),
                    _ScanRafflePill(
                      onTap: () => AuthGate.guard(
                        context,
                        () => context.push(AppRoutes.raffleScan),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Toggle
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: RafflesToggle(
                selected: tab,
                onChanged: onTabSelected,
                allLabel: l10n.rafflesTabAll,
                myLabel: l10n.rafflesTabMine,
              ),
            ),
            SizedBox(height: 16.h),

            // List
            Expanded(
              child: FwzRefreshWrapper(
                onRefresh: vm.reload,
                child: vm.isLoading
                    ? ListView.separated(
                        // Clamping physics: FwzRefreshWrapper needs the
                        // overscroll events iOS bouncing never sends
                        physics: const ClampingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                        itemCount: 5,
                        separatorBuilder: (_, _) => SizedBox(height: 12.h),
                        itemBuilder: (_, _) => ShimmerBox(
                          width: double.infinity,
                          height: 88.h,
                          borderRadius: context.eventRadius.xl,
                        ),
                      )
                    // Load failure: an error state with retry
                    : vm.hasError
                    ? _ErrorState(message: vm.errorMessage, onRetry: vm.reload)
                    : visible.isEmpty
                    ? _EmptyState(
                        tab: tab,
                        onBrowseAll: () => onTabSelected(RafflesTab.all),
                      )
                    : ListView.separated(
                        physics: const ClampingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => SizedBox(height: 12.h),
                        itemBuilder: (_, index) {
                          final raffle = visible[index];
                          return RaffleRowCard(
                            raffle: raffle,
                            // My Raffles rows: no trailing pill or button
                            showTrailing: tab == RafflesTab.all,
                            onTap: () => RaffleDetailSheet.show(
                              context,
                              raffleId: raffle.id,
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Scan Raffle" pill that opens the camera; intrinsic width, since the
/// Arabic label is longer.
class _ScanRafflePill extends StatelessWidget {
  final VoidCallback onTap;

  const _ScanRafflePill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 36.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: context.eventColors.stateHover,
          borderRadius: context.eventRadii.full,
          border: Border.all(color: context.eventColors.borderStrong, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20.r,
              height: 20.r,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4.r),
                border: Border.all(
                  color: context.eventColors.actionPrimaryBg,
                  width: 2,
                ),
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsBold.qrCode,
                  size: 12.r,
                  color: context.eventColors.actionPrimaryBg,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              l10n.raffleScanCta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.eventText
                  .style(EventTextKind.labelMd)
                  .copyWith(color: context.eventColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Load error with retry, scrollable so pull-to-refresh still works.
class _ErrorState extends StatelessWidget {
  final String? message;
  final Future<void> Function() onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 80.h, 24.w, 24.h),
      children: [
        PhosphorIcon(
          PhosphorIconsRegular.warningCircle,
          size: 56.r,
          color: context.eventColors.statusDangerFg,
        ),
        SizedBox(height: 16.h),
        Text(
          message ?? l10n.rafflesLoadError,
          textAlign: TextAlign.center,
          style: context.eventText
              .style(EventTextKind.bodyMd)
              .copyWith(color: context.eventColors.textSecondary),
        ),
        SizedBox(height: 24.h),
        SizedBox(
          width: 140.w,
          child: CustomButton(text: l10n.activationsRetry, onPressed: onRetry),
        ),
      ],
    );
  }
}

/// Per-tab empty state, scrollable so pull-to-refresh still works.
class _EmptyState extends StatelessWidget {
  final RafflesTab tab;
  final VoidCallback onBrowseAll;

  const _EmptyState({required this.tab, required this.onBrowseAll});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mine = tab == RafflesTab.mine;
    return EventEmptyStateList(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
      child: EventEmptyState(
        icon: PhosphorIconsRegular.magicWand,
        title: mine ? l10n.rafflesEmptyMine : l10n.rafflesEmpty,
        body: mine ? l10n.rafflesEmptyMineBody : l10n.rafflesEmptyBody,
        actionLabel: mine ? l10n.rafflesBrowseAction : null,
        onAction: mine ? onBrowseAll : null,
      ),
    );
  }
}
