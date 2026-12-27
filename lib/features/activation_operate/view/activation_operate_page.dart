import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/common/sheets/action_error_sheet.dart';
import 'package:fwz/common/sheets/confirm_action_sheet.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/activation/assigned_activation_model.dart';
import 'package:fwz/data/models/participation/participation_model.dart';
import 'package:fwz/features/activation_operate/view/widgets/operate_call_next_card.dart';
import 'package:fwz/features/activation_operate/view/widgets/operate_participant_card.dart';
import 'package:fwz/features/activation_operate/view/widgets/operate_report_sheet.dart';
import 'package:fwz/features/activation_operate/view/widgets/operate_shimmer.dart';
import 'package:fwz/features/activation_operate/view/widgets/operate_slot_available_label.dart';
import 'package:fwz/features/activation_operate/view/widgets/operate_tab_toggle.dart';
import 'package:fwz/features/activation_operate/view_model/activation_operate_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

// Action handlers (top-level so both lists can call them)
void _showActionFailure(
  BuildContext context,
  AppLocalizations l10n,
  OperateActionOutcome outcome,
  String genericMessage,
) {
  final message = outcome == OperateActionOutcome.invalidTransition
      ? l10n.operateStaleParticipationMessage
      : genericMessage;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// "Name · #Q12" (queue number alone without a name) for confirm messages.
String _playerLabel(AppLocalizations l10n, ParticipationModel participation) {
  final queueLabel = l10n.operateQueueNumber(
    '${participation.queueNumber ?? '-'}',
  );
  final name = participation.user?.displayName;
  return (name != null && name.isNotEmpty) ? '$name · $queueLabel' : queueLabel;
}

/// Yes / No sheet before an operator action. Runs [action] on Yes (the
/// button shows the loading) and returns its outcome; null when backed out.
Future<OperateActionOutcome?> _confirmAction(
  BuildContext context, {
  required IconData icon,
  required Color tone,
  required String title,
  required String message,
  required Future<OperateActionOutcome> Function() action,
}) async {
  final l10n = AppLocalizations.of(context)!;
  OperateActionOutcome? outcome;
  await showConfirmActionSheet(
    context,
    title: title,
    message: message,
    iconData: icon,
    iconHasBackground: true,
    actionColor: tone,
    confirmLabel: l10n.operateRemoveConfirmYes,
    cancelLabel: l10n.operateRemoveConfirmNo,
    closeOnConfirm: true,
    onConfirm: () async {
      outcome = await action();
    },
  );
  return outcome;
}

Future<void> _handleCallNext(
  BuildContext context,
  ActivationOperateViewModel vm,
) async {
  final l10n = AppLocalizations.of(context)!;
  final outcome = await vm.callNext();
  if (!context.mounted || outcome == OperateActionOutcome.success) return;

  final error = vm.lastCallNextError;
  if (error?.code == AppErrorCode.participationQueueEmpty) {
    await showActionErrorSheet(
      context,
      icon: PhosphorIconsBold.usersFour,
      title: l10n.operateQueueEmptyTitle,
      subtitle: l10n.operateQueueEmptyMessage,
    );
    return;
  }
  if (error?.code == AppErrorCode.participationWaitingAreaFull) {
    final occupancy = error?.details?['occupancy'] as int? ?? 0;
    final capacity = error?.details?['capacity'] as int? ?? 0;
    await showActionErrorSheet(
      context,
      icon: PhosphorIconsBold.usersFour,
      title: l10n.operateWaitingAreaFullTitle,
      subtitle: l10n.operateWaitingAreaFullMessage(occupancy, capacity),
    );
    return;
  }

  // Anything else (network error, unrecognized code) — generic snackbar.
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l10n.operateCallNextFailed)));
}

Future<void> _handlePlay(
  BuildContext context,
  ActivationOperateViewModel vm,
  ParticipationModel participation,
) async {
  final l10n = AppLocalizations.of(context)!;
  final outcome = await vm.markPlaying(participation);
  if (!context.mounted || outcome == OperateActionOutcome.success) return;

  // Playing area full gets the same sheet as a full waiting area.
  final error = vm.lastActionError;
  if (error?.code == AppErrorCode.participationPlayingAreaFull) {
    final occupancy = error?.details?['occupancy'] as int? ?? 0;
    final capacity = error?.details?['capacity'] as int? ?? 0;
    await showActionErrorSheet(
      context,
      icon: PhosphorIconsBold.usersFour,
      title: l10n.operatePlayingAreaFullTitle,
      subtitle: l10n.operatePlayingAreaFullMessage(occupancy, capacity),
    );
    return;
  }

  _showActionFailure(context, l10n, outcome, l10n.operatePlayFailed);
}

Future<void> _handleResult(
  BuildContext context,
  ActivationOperateViewModel vm,
  ParticipationModel participation,
  String result,
) async {
  final l10n = AppLocalizations.of(context)!;
  final colors = context.appColors;
  final (icon, tone, title) = switch (result) {
    ParticipationResult.win => (
      PhosphorIconsBold.trophy,
      colors.success,
      l10n.operateWinConfirmTitle,
    ),
    ParticipationResult.lose => (
      PhosphorIconsBold.xCircle,
      colors.danger,
      l10n.operateLoseConfirmTitle,
    ),
    _ => (
      PhosphorIconsBold.handshake,
      colors.highlight,
      l10n.operateDrawConfirmTitle,
    ),
  };
  final outcome = await _confirmAction(
    context,
    icon: icon,
    tone: tone,
    title: title,
    message: l10n.operateResultConfirmMessage(
      _playerLabel(l10n, participation),
    ),
    action: () => vm.submitResult(participation, result),
  );
  if (outcome == null || !context.mounted) return;
  if (outcome == OperateActionOutcome.success) return;
  _showActionFailure(context, l10n, outcome, l10n.operateResultFailed);
}

Future<void> _handleCancel(
  BuildContext context,
  ActivationOperateViewModel vm,
  ParticipationModel participation,
) async {
  final l10n = AppLocalizations.of(context)!;
  final outcome = await _confirmAction(
    context,
    icon: PhosphorIconsBold.xCircle,
    tone: context.appColors.danger,
    title: l10n.operateCancelConfirmTitle,
    message: l10n.operateCancelConfirmMessage(
      _playerLabel(l10n, participation),
    ),
    action: () => vm.cancel(participation),
  );
  if (outcome == null || !context.mounted) return;
  if (outcome == OperateActionOutcome.success) return;
  _showActionFailure(context, l10n, outcome, l10n.operateCancelFailed);
}

Future<void> _handleReport(
  BuildContext context,
  ActivationOperateViewModel vm,
  ParticipationModel participation,
) async {
  final l10n = AppLocalizations.of(context)!;
  final queueLabel = l10n.operateQueueNumber(
    '${participation.queueNumber ?? '-'}',
  );
  final choice = await showOperateReportSheet(
    context,
    queueLabel: queueLabel,
    playerName: participation.user?.displayName,
  );
  if (choice == null || !context.mounted) return;
  final (reason, details) = choice;
  final outcome = await vm.report(
    participation,
    reason: reason,
    details: details,
  );
  if (!context.mounted || outcome == OperateActionOutcome.success) return;
  _showActionFailure(context, l10n, outcome, l10n.operateReportFailed);
}

Future<void> _handleRemove(
  BuildContext context,
  ActivationOperateViewModel vm,
  ParticipationModel participation,
) async {
  final l10n = AppLocalizations.of(context)!;
  final outcome = await _confirmAction(
    context,
    icon: PhosphorIconsBold.trash,
    tone: context.appColors.danger,
    title: l10n.operateRemoveConfirmTitle,
    message: l10n.operateRemoveConfirmMessage,
    action: () => vm.remove(participation),
  );
  if (outcome == null || !context.mounted) return;
  if (outcome == OperateActionOutcome.success) return;
  _showActionFailure(context, l10n, outcome, l10n.operateRemoveFailed);
}

/// Activation Admin landing page: call the next player, start play and
/// record results across the Waiting and Playing tabs.
class ActivationOperatePage extends StatelessWidget {
  const ActivationOperatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ActivationOperateViewModel>(
      create: (_) => ActivationOperateViewModel(),
      child: const _ActivationOperateView(),
    );
  }
}

class _ActivationOperateView extends StatelessWidget {
  const _ActivationOperateView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ActivationOperateViewModel>();

    return Scaffold(
      backgroundColor: context.appColors.background,
      body: AppSafeArea(
        top: true,
        child: Column(
          children: [
            _TopBar(
              title: vm.selected?.name,
              activeLabel: vm.selected != null
                  ? AppLocalizations.of(context)!.operateStatusActive
                  : null,
            ),
            Expanded(child: _Body(vm: vm)),
          ],
        ),
      ),
    );
  }
}

// Back arrow, activation name and "Active" badge in one row.
class _TopBar extends StatelessWidget {
  final String? title;
  final String? activeLabel;
  const _TopBar({this.title, this.activeLabel});

  @override
  Widget build(BuildContext context) {
    final borderColor = context.appColors.border;
    final iconColor = context.appColors.ink;
    final titleColor = context.appColors.ink;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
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
          if (title != null) ...[
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
            ),
          ],
          if (activeLabel != null) ...[
            SizedBox(width: 8.w),
            _ActiveBadge(label: activeLabel!),
          ],
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final ActivationOperateViewModel vm;
  const _Body({required this.vm});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (vm.isLoadingAssigned) {
      return const OperateShimmer();
    }

    if (vm.hasLoadError) {
      return _CenteredMessage(
        message: l10n.operateLoadAssignedFailed,
        onRetry: vm.retryLoadAssigned,
      );
    }

    if (vm.hasNoAssignedActivations) {
      return _CenteredMessage(message: l10n.operateNoAssignedActivations);
    }

    final selected = vm.selected;
    if (selected == null) {
      return _ActivationPicker(vm: vm);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (vm.assigned.length > 1) ...[
                _ActivationSwitcher(vm: vm),
                SizedBox(height: 12.h),
              ],
              OperateTabToggle(selected: vm.tab, onTabSelected: vm.setTab),
              // Free playing slots (Playing tab only)
              if (vm.tab == OperateTab.playing)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Center(
                    child: OperateSlotAvailableLabel(
                      available: vm.availablePlayingSlots,
                      capacity: vm.playingAreaCapacity,
                      color: context.appColors.hint,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          // Min-height = viewport so pull-to-refresh works on short lists;
          // the LayoutBuilder must stay outside the scroll view.
          child: LayoutBuilder(
            builder: (context, constraints) {
              return FwzRefreshWrapper(
                onRefresh: vm.refreshRoster,
                color: Theme.of(context).colorScheme.primary,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: vm.tab == OperateTab.waiting
                        ? _WaitingList(vm: vm)
                        : _PlayingList(vm: vm),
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

// "Active" status pill
class _ActiveBadge extends StatelessWidget {
  final String label;
  const _ActiveBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final bg = context.appColors.success.withValues(alpha: 0.18);
    final border = context.appColors.success.withValues(alpha: 0.5);
    final fg = context.appColors.success;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.r,
            height: 6.r,
            decoration: BoxDecoration(shape: BoxShape.circle, color: fg),
          ),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(fontSize: 10.sp, color: fg),
          ),
        ],
      ),
    );
  }
}

class _WaitingList extends StatelessWidget {
  final ActivationOperateViewModel vm;
  const _WaitingList({required this.vm});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OperateCallNextCard(
          availableSlots: vm.availableWaitingSlots,
          waitingAreaCapacity: vm.waitingAreaCapacity,
          isLoading: vm.isCallingNext,
          isEnabled: vm.canCallNext,
          onTap: () => _handleCallNext(context, vm),
        ),
        SizedBox(height: 12.h),
        if (vm.isLoadingRoster)
          const OperateListShimmer()
        else if (vm.hasRosterError)
          _CenteredMessage(
            message: l10n.operateLoadRosterFailed,
            onRetry: vm.retryLoadRoster,
          )
        else if (vm.waiting.isEmpty)
          _EmptyState(message: l10n.operateEmptyWaiting)
        else
          for (final p in vm.waiting) ...[
            OperateParticipantCard.waiting(
              participation: p,
              elapsed: vm.elapsedSince(p.calledAt),
              isActing: vm.isActingOn(p.id),
              canPlay: vm.canPlay,
              onPlay: () => _handlePlay(context, vm, p),
              onCancel: () => _handleCancel(context, vm, p),
              onReport: () => _handleReport(context, vm, p),
            ),
            SizedBox(height: 12.h),
          ],
      ],
    );
  }
}

class _PlayingList extends StatelessWidget {
  final ActivationOperateViewModel vm;
  const _PlayingList({required this.vm});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (vm.isLoadingRoster) {
      return const OperateListShimmer();
    }

    if (vm.hasRosterError) {
      return _CenteredMessage(
        message: l10n.operateLoadRosterFailed,
        onRetry: vm.retryLoadRoster,
      );
    }

    if (vm.playing.isEmpty) {
      return _EmptyState(message: l10n.operateEmptyPlaying);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in vm.playing) ...[
          OperateParticipantCard.playing(
            participation: p,
            elapsed: vm.elapsedSince(p.playedAt),
            isActing: vm.isActingOn(p.id),
            onResult: (result) => _handleResult(context, vm, p, result),
            onRemove: () => _handleRemove(context, vm, p),
            onReport: () => _handleReport(context, vm, p),
          ),
          SizedBox(height: 12.h),
        ],
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 32.h),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.sp, color: context.appColors.hint),
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const _CenteredMessage({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final textColor = context.appColors.ink;
    final accent = Theme.of(context).colorScheme.primary;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: textColor),
            ),
            if (onRetry != null) ...[
              SizedBox(height: 12.h),
              TextButton(
                onPressed: onRetry,
                child: Text(
                  AppLocalizations.of(context)!.commonTryAgain,
                  style: TextStyle(color: accent),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActivationPicker extends StatelessWidget {
  final ActivationOperateViewModel vm;
  const _ActivationPicker({required this.vm});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 16.h),
      children: [
        Text(
          l10n.operateSelectActivation,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: context.appColors.ink,
          ),
        ),
        SizedBox(height: 12.h),
        for (final a in vm.assigned) ...[
          _ActivationTile(activation: a, onTap: () => vm.selectActivation(a)),
          SizedBox(height: 8.h),
        ],
      ],
    );
  }
}

class _ActivationSwitcher extends StatelessWidget {
  final ActivationOperateViewModel vm;
  const _ActivationSwitcher({required this.vm});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bg = context.appColors.surface;
    final border = context.appColors.border;
    final accent = Theme.of(context).colorScheme.primary;
    final subText = context.appColors.hint;

    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        backgroundColor: bg,
        builder: (_) => SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.operateSelectActivation,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: context.appColors.ink,
                  ),
                ),
                SizedBox(height: 12.h),
                for (final a in vm.assigned) ...[
                  _ActivationTile(
                    activation: a,
                    onTap: () {
                      vm.selectActivation(a);
                      Navigator.of(context).pop();
                    },
                  ),
                  SizedBox(height: 8.h),
                ],
              ],
            ),
          ),
        ),
      ),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Icon(PhosphorIconsBold.arrowsClockwise, size: 14.r, color: accent),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                l10n.operateSelectActivation,
                style: TextStyle(fontSize: 12.sp, color: subText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivationTile extends StatelessWidget {
  final AssignedActivationModel activation;
  final VoidCallback onTap;
  const _ActivationTile({required this.activation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bg = context.appColors.surface;
    final border = context.appColors.border;
    final textColor = context.appColors.ink;
    final iconColor = context.appColors.hint;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                activation.name,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ),
            Icon(PhosphorIconsBold.caretRight, size: 16.r, color: iconColor),
          ],
        ),
      ),
    );
  }
}
