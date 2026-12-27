import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_entry_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Drawn participant card: name, status pill, and Win/Lose/Report pills
/// while pending, else the prize name.
class RaffleDrawEntryCard extends StatelessWidget {
  final RaffleDrawEntryModel entry;
  final bool isActing;
  final VoidCallback onWin;
  final VoidCallback onLose;
  final VoidCallback onReport;

  const RaffleDrawEntryCard({
    super.key,
    required this.entry,
    required this.isActing,
    required this.onWin,
    required this.onLose,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final cardBg = context.appColors.surface;
    final cardBorder = context.appColors.border;
    final nameColor = context.appColors.ink;
    final subText = context.appColors.hint;
    final spinnerColor = Theme.of(context).colorScheme.primary;

    final playBg = context.appColors.success;
    final playFg = context.appColors.onAccent;
    final negativeBg = context.appColors.danger;
    final negativeFg = context.appColors.onAccent;
    final reportBg = context.appColors.info.withValues(alpha: 0.18);
    final reportFg = context.appColors.ink;

    final reportedColor = context.appColors.info;
    final statusColor = switch (entry.status) {
      RaffleDrawEntryStatus.won => playBg,
      RaffleDrawEntryStatus.lost => negativeBg,
      RaffleDrawEntryStatus.reported => reportedColor,
      _ => null,
    };
    final statusLabel = switch (entry.status) {
      RaffleDrawEntryStatus.won => l10n.raffleWonPill,
      RaffleDrawEntryStatus.lost => l10n.raffleLostPill,
      RaffleDrawEntryStatus.reported => l10n.raffleDrawStatusReported,
      _ => null,
    };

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
                children: [
                  Expanded(
                    child: Text(
                      entry.user?.label ?? '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                        color: nameColor,
                      ),
                    ),
                  ),
                  if (statusLabel != null && statusColor != null) ...[
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w900,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (entry.isPending) ...[
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: _Pill(
                        icon: PhosphorIconsBold.gameController,
                        label: l10n.raffleDrawResolveWon,
                        bg: playBg,
                        fg: playFg,
                        onTap: isActing ? null : onWin,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _Pill(
                        icon: PhosphorIconsBold.xCircle,
                        label: l10n.raffleDrawResolveLost,
                        bg: negativeBg,
                        fg: negativeFg,
                        onTap: isActing ? null : onLose,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _Pill(
                        icon: PhosphorIconsBold.speakerHigh,
                        label: l10n.raffleDrawReportButton,
                        bg: reportBg,
                        fg: reportFg,
                        onTap: isActing ? null : onReport,
                      ),
                    ),
                  ],
                ),
              ] else if (entry.prize != null) ...[
                SizedBox(height: 4.h),
                Text(
                  entry.prize!.name,
                  style: TextStyle(fontSize: 12.sp, color: subText),
                ),
              ],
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
              child: FwzSpinner(size: 28.r, color: spinnerColor),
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
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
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
              style: TextStyle(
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
