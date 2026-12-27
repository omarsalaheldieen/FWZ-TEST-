import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/participation/participation_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Completed-section row: result + "Completed" badges for finished plays,
/// else one Removed (cancelled/removed/flushed) or Reported badge.
class MyQueueHistoryRow extends StatelessWidget {
  final ParticipationModel participation;

  const MyQueueHistoryRow({super.key, required this.participation});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final cardBg = context.eventColors.bgSurface;
    final border = context.eventColors.borderDefault;
    final nameColor = context.eventColors.textPrimary;

    final isCompleted = participation.status == ParticipationStatus.completed;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border.all(color: border),
        borderRadius: context.eventRadii.xl,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              participation.activationName ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.eventText.style(EventTextKind.labelLg).copyWith(color: nameColor),
            ),
          ),
          SizedBox(width: 8.w),
          if (isCompleted && participation.result != null) ...[
            _ResultBadge(result: participation.result!, l10n: l10n),
            SizedBox(width: 6.w),
            _CompletedBadge(l10n: l10n),
          ] else
            _StatusBadge(status: participation.status, l10n: l10n),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color border;
  final Color fg;
  const _Badge({
    required this.icon,
    required this.label,
    required this.bg,
    required this.border,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20.h,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border),
        borderRadius: context.eventRadii.full,
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.r, color: fg),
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

class _ResultBadge extends StatelessWidget {
  final String result;
  final AppLocalizations l10n;
  const _ResultBadge({required this.result, required this.l10n});

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final IconData icon;
    late final Color bg;
    late final Color border;
    late final Color fg;

    switch (result) {
      case ParticipationResult.win:
        label = l10n.activationsScoreWin;
        icon = PhosphorIconsBold.thumbsUp;
        bg = context.eventColors.statusSuccessFg;
        border = context.eventColors.statusSuccessFg;
        fg = context.eventColors.textOnStatus;
        break;
      case ParticipationResult.lose:
        label = l10n.activationsScoreLose;
        icon = PhosphorIconsBold.thumbsDown;
        bg = context.eventColors.statusDangerFg;
        border = context.eventColors.statusDangerFg;
        fg = context.eventColors.textOnStatus;
        break;
      case ParticipationResult.draw:
      default:
        label = l10n.activationsScoreDraw;
        // Fixed style in both themes, same as the operate Draw pill.
        icon = PhosphorIconsBold.handshake;
        bg = MediaColors.text;
        border = MediaColors.text;
        fg = context.eventMediaColors.bgCanvas;
    }

    return _Badge(icon: icon, label: label, bg: bg, border: border, fg: fg);
  }
}

class _CompletedBadge extends StatelessWidget {
  final AppLocalizations l10n;
  const _CompletedBadge({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final bg = context.eventColors.statusSuccessBg;
    final border = context.eventColors.statusSuccessBorder;
    return _Badge(
      icon: PhosphorIconsBold.checkCircle,
      label: l10n.myQueuesStatusCompleted,
      bg: bg,
      border: border,
      fg: context.eventColors.statusSuccessFg,
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final AppLocalizations l10n;
  const _StatusBadge({required this.status, required this.l10n});

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final IconData icon;
    late final Color bg;
    late final Color border;
    late final Color fg;

    switch (status) {
      case ParticipationStatus.cancelled:
      case ParticipationStatus.removed:
      case ParticipationStatus.flushed:
        // Cancelled, removed and flushed share one "Removed" style.
        label = l10n.myQueuesStatusRemoved;
        icon = PhosphorIconsBold.xCircle;
        bg = context.eventColors.statusDangerBg;
        border = context.eventColors.statusDangerBorder;
        fg = context.eventColors.statusDangerFg;
        break;
      case ParticipationStatus.reported:
        label = l10n.myQueuesStatusReported;
        icon = PhosphorIconsBold.note;
        bg = context.eventColors.bgSurfaceRaised;
        border = context.eventColors.bgSurfaceRaised;
        fg = context.eventColors.textSecondary;
        break;
      default:
        // Fallback for unknown statuses (LEFT is filtered out upstream).
        label = l10n.myQueuesStatusRemoved;
        icon = PhosphorIconsBold.signOut;
        bg = context.eventColors.bgSurfaceRaised;
        border = context.eventColors.bgSurfaceRaised;
        fg = context.eventColors.textSecondary;
    }

    return _Badge(icon: icon, label: label, bg: bg, border: border, fg: fg);
  }
}
