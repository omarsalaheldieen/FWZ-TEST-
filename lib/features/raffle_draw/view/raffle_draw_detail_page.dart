import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_entry_model.dart';
import 'package:fwz/features/raffle_draw/view/raffle_draw_navigation.dart';
import 'package:fwz/features/raffle_draw/view/raffle_draw_scan_page.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_call_card.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_entry_card.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_resolve_confirm_sheet.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_search_bar.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_search_result_row.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_shimmer.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_states.dart';
import 'package:fwz/features/raffle_draw/view_model/raffle_draw_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Draw screen for one raffle: search, a draw CTA and the DRAWN entries,
/// each resolved through a required-note confirm sheet.
class RaffleDrawDetailPage extends StatelessWidget {
  final RaffleDrawViewModel viewModel;
  const RaffleDrawDetailPage({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RaffleDrawViewModel>.value(
      value: viewModel,
      child: const _RaffleDrawDetailView(),
    );
  }
}

class _RaffleDrawDetailView extends StatelessWidget {
  const _RaffleDrawDetailView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RaffleDrawViewModel>();

    return Scaffold(
      backgroundColor: context.appColors.background,
      body: AppSafeArea(
        top: true,
        child: Column(
          children: [
            _DetailTopBar(
              title: vm.selected?.title,
              onScan: () => Navigator.of(context).push(
                raffleDrawNormalPageRoute<void>(
                  RaffleDrawScanPage(raffleId: vm.selected!.id, viewModel: vm),
                ),
              ),
            ),
            Expanded(child: _DetailBody(vm: vm)),
          ],
        ),
      ),
    );
  }
}

class _DetailTopBar extends StatelessWidget {
  final String? title;
  final VoidCallback onScan;
  const _DetailTopBar({this.title, required this.onScan});

  @override
  Widget build(BuildContext context) {
    final borderColor = context.appColors.border;
    final iconColor = context.appColors.ink;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: borderColor),
              ),
              child: Icon(
                PhosphorIconsBold.arrowLeft,
                size: 18.r,
                color: iconColor,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              title ?? l10n.raffleDrawTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w900,
                color: iconColor,
              ),
            ),
          ),
          GestureDetector(
            onTap: onScan,
            behavior: HitTestBehavior.opaque,

            child: Container(
              height: 36.h,
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.25),
                  width: 1,
                ),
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
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: PhosphorIcon(
                        PhosphorIconsBold.qrCode,
                        size: 12.r,
                        color: context.appColors.ink,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    l10n.raffleScanCta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: context.appColors.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final RaffleDrawViewModel vm;
  const _DetailBody({required this.vm});

  @override
  Widget build(BuildContext context) {
    // Full-page shimmer on the first load only (refresh has its own spinner)
    final isInitialLoad =
        (vm.isLoadingPool && vm.pool == null) ||
        (vm.isLoadingParticipants && vm.drawnParticipants.isEmpty);

    if (isInitialLoad) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        child: RaffleDrawPoolShimmer(),
      );
    }

    // Search pinned above the refreshable region
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 12.h),
          child: RaffleDrawSearchBar(
            // Keyed on search state so clearSearch() resets the typed query
            key: ValueKey(vm.isSearchActive),
            isSearching: vm.isSearching,
            onSearch: (q) => vm.search(q),
            onClear: vm.clearSearch,
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return FwzRefreshWrapper(
                onRefresh: vm.refresh,
                color: Theme.of(context).colorScheme.primary,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 90.h),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: _PoolTab(vm: vm),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PoolTab extends StatelessWidget {
  final RaffleDrawViewModel vm;
  const _PoolTab({required this.vm});

  /// Draws one random winner at once (no sheets); they appear in the list
  /// after the VM's quiet refetch.
  Future<void> _drawLuckyOne(
    BuildContext context,
    RaffleDrawViewModel vm,
  ) async {
    final outcome = await vm.drawRandom();
    if (!context.mounted) return;
    if (outcome != RaffleDrawActionOutcome.success) {
      showRaffleDrawError(context, vm);
    }
  }

  /// Draws the tapped search result; success clears the search (back to the
  /// drawn list), failure keeps it for a retry.
  Future<void> _drawSearchResult(
    BuildContext context,
    RaffleDrawUserRef user,
  ) async {
    final outcome = await vm.drawManual(userId: user.id);
    if (!context.mounted) return;
    if (outcome == RaffleDrawActionOutcome.success) {
      vm.clearSearch();
    } else {
      showRaffleDrawError(context, vm);
    }
  }

  Future<void> _resolve(
    BuildContext context,
    RaffleDrawEntryModel entry,
    String status,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final title = switch (status) {
      'WON' => l10n.raffleDrawConfirmWinTitle,
      'LOST' => l10n.raffleDrawConfirmLoseTitle,
      _ => l10n.raffleDrawConfirmReportTitle,
    };
    final note = await showRaffleDrawResolveConfirmSheet(
      context,
      title: title,
      participantName: entry.user?.label ?? '',
    );
    if (note == null || !context.mounted) return;
    final outcome = await vm.resolveEntry(entry.id, status: status, note: note);
    if (!context.mounted || outcome == RaffleDrawActionOutcome.success) return;
    showRaffleDrawResolveError(context, vm);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = context.appColors.ink;

    final searchResults = vm.searchResults;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RaffleDrawCallCard(
          poolSize: vm.pool?.poolSize ?? 0,
          isLoading: vm.isDrawing,
          onTap: () => _drawLuckyOne(context, vm),
        ),
        SizedBox(height: 16.h),
        if (searchResults != null) ...[
          Text(
            l10n.raffleDrawPoolSize(searchResults.length),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          SizedBox(height: 12.h),
          if (searchResults.isEmpty)
            RaffleDrawEmptyState(message: l10n.raffleDrawEmptyPool)
          else
            for (final member in searchResults) ...[
              RaffleDrawSearchResultRow(
                member: member,
                isLoading: vm.isDrawing,
                onDraw: () => _drawSearchResult(context, member),
              ),
              SizedBox(height: 8.h),
            ],
        ] else if (vm.isLoadingParticipants)
          const RaffleDrawCardsShimmer()
        else if (vm.hasParticipantsError)
          RaffleDrawCenteredMessage(
            message: l10n.raffleDrawLoadCardsFailed,
            onRetry: vm.retryLoadParticipants,
          )
        else if (vm.drawnParticipants.isEmpty)
          RaffleDrawEmptyState(message: l10n.raffleDrawEmptyCards)
        else
          for (final entry in vm.drawnParticipants) ...[
            RaffleDrawEntryCard(
              entry: entry,
              isActing: vm.isResolvingEntry(entry.id),
              onWin: () => _resolve(context, entry, 'WON'),
              onLose: () => _resolve(context, entry, 'LOST'),
              onReport: () => _resolve(context, entry, 'REPORTED'),
            ),
            SizedBox(height: 8.h),
          ],
      ],
    );
  }
}
