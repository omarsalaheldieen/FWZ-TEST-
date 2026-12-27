import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/participation/participation_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// A waiting or playing participant row. Shows the display name (queue
/// number as fallback) and dims under a spinner while an action runs.
class OperateParticipantCard extends StatelessWidget {
  final ParticipationModel participation;
  final String elapsed;
  final bool isActing;

  /// Waiting variant: false shows Play disabled (playing area full); a tap
  /// still rechecks and explains.
  final bool canPlay;

  /// Waiting-area variant: Play (primary) + Cancel + Report.
  final VoidCallback? onPlay;

  /// Playing-area variant: Win / Lose / Draw (primary) + Report + Delete.
  final ValueChanged<String>? onResult;

  /// Waiting-area variant only — POST /participations/:id/cancel.
  final VoidCallback? onCancel;

  /// Both variants — opens the report-reason sheet.
  final VoidCallback onReport;

  /// Playing-area variant only — POST /participations/:id/remove
  /// (after a confirmation sheet the caller owns).
  final VoidCallback? onRemove;

  const OperateParticipantCard.waiting({
    super.key,
    required this.participation,
    required this.elapsed,
    required this.isActing,
    this.canPlay = true,
    required VoidCallback this.onPlay,
    required VoidCallback this.onCancel,
    required this.onReport,
  }) : onResult = null,
       onRemove = null;

  const OperateParticipantCard.playing({
    super.key,
    required this.participation,
    required this.elapsed,
    required this.isActing,
    required ValueChanged<String> this.onResult,
    required VoidCallback this.onRemove,
    required this.onReport,
  }) : onPlay = null,
       onCancel = null,
       canPlay = true;

  bool get _isWaitingVariant => onPlay != null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final queueLabel = l10n.operateQueueNumber(
      '${participation.queueNumber ?? '-'}',
    );
    final displayName = participation.user?.displayName;
    final primaryLabel = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : queueLabel;
    final showQueueSubline = primaryLabel != queueLabel;

    final cardBg = context.appColors.surface;
    final cardBorder = context.appColors.border;
    final nameColor = context.appColors.ink;
    final secondaryColor = context.appColors.hint;
    final spinnerColor = Theme.of(context).colorScheme.primary;

    // Play / Win — success green.
    final playBg = context.appColors.success;
    final playFg = context.appColors.onAccent;

    // Cancel / Lose — negative red (a different red per theme).
    final negativeBg = context.appColors.danger;
    final negativeFg = context.appColors.onAccent;

    // Report (primary pill) — purple tint, no border.
    final reportBg = context.appColors.info.withValues(alpha: 0.18);
    final reportFg = context.appColors.ink;

    // Draw — fixed tint bg, same text colour as Win/Lose.
    final drawBg = context.appColors.highlight;
    final drawFg = playFg;

    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _isWaitingVariant
                        ? Text(
                            primaryLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w900,
                              color: nameColor,
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                primaryLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w900,
                                  color: nameColor,
                                ),
                              ),
                              if (showQueueSubline) ...[
                                SizedBox(height: 2.h),
                                Text(
                                  queueLabel,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: secondaryColor,
                                  ),
                                ),
                              ],
                            ],
                          ),
                  ),
                  SizedBox(width: 4.w),
                  if (_isWaitingVariant) ...[
                    _Pill(
                      icon: PhosphorIconsBold.gameController,
                      label: l10n.operatePlayButton,
                      bg: canPlay ? playBg : context.appColors.border,
                      fg: canPlay ? playFg : context.appColors.hint,
                      onTap: isActing ? null : onPlay,
                    ),
                    SizedBox(width: 4.w),
                    _Pill(
                      icon: PhosphorIconsBold.xCircle,
                      label: l10n.operateCancelButton,
                      bg: negativeBg,
                      fg: negativeFg,
                      onTap: isActing ? null : onCancel,
                    ),
                    SizedBox(width: 4.w),
                    _Pill(
                      icon: PhosphorIconsBold.speakerHigh,
                      label: l10n.operateReportButton,
                      bg: reportBg,
                      fg: reportFg,
                      onTap: isActing ? null : onReport,
                    ),
                  ] else
                    Text(
                      elapsed,
                      style: TextStyle(fontSize: 12.sp, color: secondaryColor),
                    ),
                ],
              ),
              if (!_isWaitingVariant) ...[
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: _Pill(
                        icon: PhosphorIconsBold.gameController,
                        label: l10n.operateWinButton,
                        bg: playBg,
                        fg: playFg,
                        onTap: isActing
                            ? null
                            : () => onResult?.call(ParticipationResult.win),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _Pill(
                        icon: PhosphorIconsBold.xCircle,
                        label: l10n.operateLoseButton,
                        bg: negativeBg,
                        fg: negativeFg,
                        onTap: isActing
                            ? null
                            : () => onResult?.call(ParticipationResult.lose),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _Pill(
                        icon: PhosphorIconsBold.handshake,
                        label: l10n.operateDrawButton,
                        bg: drawBg,
                        fg: drawFg,
                        onTap: isActing
                            ? null
                            : () => onResult?.call(ParticipationResult.draw),
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 10.h),
              if (_isWaitingVariant)
                Row(
                  children: [
                    if (showQueueSubline)
                      Text(
                        queueLabel,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: secondaryColor,
                        ),
                      ),
                    const Spacer(),
                    Text(
                      elapsed,
                      style: TextStyle(fontSize: 12.sp, color: secondaryColor),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    _TextLink(
                      icon: PhosphorIconsBold.speakerHigh,
                      label: l10n.operateReportButton,
                      color: secondaryColor,
                      onTap: isActing ? null : onReport,
                    ),
                    SizedBox(width: 8.w),
                    _TextLink(
                      icon: PhosphorIconsBold.xCircle,
                      label: l10n.operateDeleteButton,
                      color: negativeBg,
                      onTap: isActing ? null : onRemove,
                    ),
                  ],
                ),
            ],
          ),
        ),
        if (isActing)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: cardBg.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: cardBorder),
              ),
              alignment: Alignment.center,
              child: FwzSpinner(size: 32.r, color: spinnerColor),
            ),
          ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;

  const _Pill({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 12.r, color: fg),
            SizedBox(width: 4.w),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 10.sp,
                fontWeight: FontWeight.w900,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Borderless icon + text link (Playing card's Report/Delete).
class _TextLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _TextLink({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 12.r, color: color),
          SizedBox(width: 4.w),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 10.sp,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
