import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/event_empty_state.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/features/my_queues/view/widgets/my_queue_active_card.dart';
import 'package:fwz/features/my_queues/view/widgets/my_queue_history_row.dart';
import 'package:fwz/features/my_queues/view/widgets/my_queue_queued_card.dart';
import 'package:fwz/features/my_queues/view/widgets/my_queue_section_header.dart';
import 'package:fwz/features/my_queues/view/widgets/my_queues_shimmer.dart';
import 'package:fwz/features/my_queues/view_model/my_queues_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// My Queues list content (no Scaffold), used by the Queue tab and the
/// Activations page toggle: Active, In queue and Completed sections.
class MyQueuesView extends StatelessWidget {
  /// Empty state's "Browse activations" action; defaults to opening the
  /// Activations page (the bottom-bar Queue tab).
  final VoidCallback? onBrowseActivations;

  const MyQueuesView({super.key, this.onBrowseActivations});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MyQueuesViewModel>(
      create: (_) => MyQueuesViewModel(),
      child: _MyQueuesBody(onBrowseActivations: onBrowseActivations),
    );
  }
}

class _MyQueuesBody extends StatelessWidget {
  final VoidCallback? onBrowseActivations;

  const _MyQueuesBody({this.onBrowseActivations});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyQueuesViewModel>();
    final l10n = AppLocalizations.of(context)!;

    if (vm.isLoading) {
      return SingleChildScrollView(
        physics: const ClampingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        child: const MyQueuesShimmer(),
      );
    }

    if (vm.hasError) {
      return _ErrorState(message: l10n.myQueuesLoadFailed, onRetry: vm.reload);
    }

    // One scroll shell for every item count, forced to at least the viewport
    // height so pull-to-refresh works on short lists. LayoutBuilder stays
    // outside the scroll view, where the height is bounded.
    return LayoutBuilder(
      builder: (context, constraints) {
        return FwzRefreshWrapper(
          onRefresh: vm.reload,
          color: context.eventColors.actionPrimaryBg,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: vm.isEmpty
                ? EdgeInsets.zero
                : EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: vm.isEmpty
                  ? _EmptyState(
                      onBrowse:
                          onBrowseActivations ??
                          () => context.push(AppRoutes.activations),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (vm.active.isNotEmpty) ...[
                          MyQueueSectionHeader(l10n.myQueuesSectionActive),
                          SizedBox(height: 10.h),
                          for (final p in vm.active) ...[
                            MyQueueActiveCard(participation: p),
                            SizedBox(height: 16.h),
                          ],
                        ],
                        if (vm.inQueue.isNotEmpty) ...[
                          MyQueueSectionHeader(l10n.myQueuesSectionInQueue),
                          SizedBox(height: 10.h),
                          for (final p in vm.inQueue) ...[
                            MyQueueQueuedCard(
                              participation: p,
                              onLeft: () =>
                                  vm.onParticipationLeft(p.activationId),
                            ),
                            SizedBox(height: 12.h),
                          ],
                          SizedBox(height: 4.h),
                        ],
                        if (vm.history.isNotEmpty) ...[
                          MyQueueSectionHeader(l10n.myQueuesSectionCompleted),
                          SizedBox(height: 10.h),
                          for (final p in vm.history) ...[
                            MyQueueHistoryRow(participation: p),
                            SizedBox(height: 10.h),
                          ],
                        ],
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// No queues, with a way to the activations.
class _EmptyState extends StatelessWidget {
  final VoidCallback onBrowse;

  const _EmptyState({required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        child: EventEmptyState(
          icon: PhosphorIconsRegular.usersFour,
          title: l10n.myQueuesEmptyTitle,
          body: l10n.myQueuesEmptyBody,
          actionLabel: l10n.emptyActionBrowseActivations,
          onAction: onBrowse,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              PhosphorIconsRegular.warningCircle,
              size: 48.sp,
              color: context.eventColors.statusDangerFg,
            ),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.eventText.style(EventTextKind.bodyMd),
            ),
            SizedBox(height: 12.h),
            TextButton(
              onPressed: onRetry,
              child: Text(
                AppLocalizations.of(context)!.commonTryAgain,
                style: context.eventText.style(EventTextKind.buttonMd).copyWith(color: context.eventColors.textAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
