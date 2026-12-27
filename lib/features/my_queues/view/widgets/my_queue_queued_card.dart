import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/app/providers/participation_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/participation/participation_model.dart';
import 'package:fwz/features/my_queues/view/widgets/queue_status_gradient_card.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// In-queue card: a plain card while QUEUED, or the orange gradient card
/// while called (WAITING_AREA); both have a Leave button.
class MyQueueQueuedCard extends StatelessWidget {
  final ParticipationModel participation;

  /// Called after a successful Leave so the caller can update its list.
  final VoidCallback onLeft;

  const MyQueueQueuedCard({
    super.key,
    required this.participation,
    required this.onLeft,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isCalled = participation.status == ParticipationStatus.waitingArea;

    if (isCalled) {
      return QueueStatusGradientCard(
        thumbnailUrl: participation.activationThumbnail,
        title: participation.activationName ?? '',
        subtitle: l10n.myQueuesQueueNumber(
          '${participation.queueNumber ?? '-'}',
        ),
        badgeIcon: PhosphorIconsBold.clockCountdown,
        badgeLabel: l10n.myQueuesStatusCalled,
        // Called: tint/yellow on brand/yellow
        anchorColor: context.eventColors.statusWarningBg,
        brightColor: context.eventColors.statusWarningBg,
        borderColor: context.eventColors.statusWarningFg,
        badgeTextColor: context.eventColors.statusWarningFg,
        badgeBackgroundColor: context.eventColors.statusWarningBg,
        badgeBorderColor: context.eventColors.statusWarningBorder,
        footer: Align(
          alignment: Alignment.centerRight,
          child: _GradientLeaveButton(
            activationId: participation.activationId,
            onLeft: onLeft,
          ),
        ),
      );
    }

    return _QueuedPlainCard(participation: participation, onLeft: onLeft);
  }
}

/// QUEUED card: thumbnail, name and queue number, status and Leave.
class _QueuedPlainCard extends StatelessWidget {
  final ParticipationModel participation;
  final VoidCallback onLeft;

  const _QueuedPlainCard({required this.participation, required this.onLeft});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final border = context.eventColors.borderDefault;
    final nameColor = context.eventColors.textPrimary;
    final subColor = context.eventColors.textSecondary;
    final accent = context.eventColors.actionPrimaryBg;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.eventColors.bgSurface,
        border: Border.all(color: border),
        borderRadius: context.eventRadii.xl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: context.eventRadii.lg,
            child: AppNetworkImage(
              imageUrl: participation.activationThumbnail,
              width: 46.r,
              height: 46.r,
              errorWidget: Container(
                width: 46.r,
                height: 46.r,
                color: accent.withValues(alpha: 0.12),
                child: Icon(
                  PhosphorIconsFill.gameController,
                  color: accent,
                  size: 22.r,
                ),
              ),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  participation.activationName ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.eventText.style(EventTextKind.labelLg).copyWith(color: nameColor),
                ),
                SizedBox(height: 2.h),
                Text(
                  l10n.myQueuesQueueNumber(
                    '${participation.queueNumber ?? '-'}',
                  ),
                  style: context.eventText.style(EventTextKind.bodySm).copyWith(color: subColor),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          // Right column: status flag over the Leave button
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _QueuedBadge(label: l10n.myQueuesStatusQueued),
              SizedBox(height: 8.h),
              _LeaveButton(
                activationId: participation.activationId,
                onLeft: onLeft,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Queued" badge: UsersFour icon on the track colour.
class _QueuedBadge extends StatelessWidget {
  final String label;
  const _QueuedBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final border = context.eventColors.bgSurfaceRaised;
    final fg = context.eventColors.textSecondary;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: border,
        border: Border.all(color: border),
        borderRadius: context.eventRadii.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(PhosphorIconsBold.usersFour, size: 11.r, color: fg),
          SizedBox(width: 4.w),
          Text(
            label,
            style: context.eventText.style(EventTextKind.badge).copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

/// QUEUED Leave button: pill outlined in the event theme's focus border.
class _LeaveButton extends StatelessWidget {
  final String activationId;
  final VoidCallback onLeft;
  const _LeaveButton({required this.activationId, required this.onLeft});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final participation = context.watch<ParticipationProvider>();
    final acting = participation.isActingFor(activationId);

    return GestureDetector(
      onTap: acting
          ? null
          : () async {
              await context.read<ParticipationProvider>().leave(activationId);
              onLeft();
            },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.md,
          border: Border.all(color: context.eventColors.actionPrimaryBg),
        ),
        child: acting
            ? FwzSpinner(size: 14.r, color: context.eventColors.textPrimary)
            : Text(
                l10n.activationsLeaveButton,
                style: context.eventText.style(EventTextKind.labelMd).copyWith(color: context.eventColors.textPrimary),
              ),
      ),
    );
  }
}

/// Called-state Leave button: the same focus-ring outlined pill.
class _GradientLeaveButton extends StatelessWidget {
  final String activationId;
  final VoidCallback onLeft;
  const _GradientLeaveButton({
    required this.activationId,
    required this.onLeft,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final participation = context.watch<ParticipationProvider>();
    final acting = participation.isActingFor(activationId);

    return GestureDetector(
      onTap: acting
          ? null
          : () async {
              await context.read<ParticipationProvider>().leave(activationId);
              onLeft();
            },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.md,
          border: Border.all(color: context.eventColors.actionPrimaryBg),
        ),
        child: acting
            ? FwzSpinner(size: 14.r, color: context.eventColors.textPrimary)
            : Text(
                l10n.activationsLeaveButton,
                style: context.eventText.style(EventTextKind.labelMd).copyWith(color: context.eventColors.textPrimary),
              ),
      ),
    );
  }
}
