import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Staff home header card: the event staff actions run against, with a
/// Switch button back to Select Event. [event] null = still resolving.
class StaffCurrentEventCard extends StatelessWidget {
  final EventModel? event;
  final VoidCallback onSwitch;

  const StaffCurrentEventCard({
    super.key,
    required this.event,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final e = event;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final accentInk = theme.colorScheme.primary;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(FwzRadius.tile.r),
        border: Border.all(
          color: colors.accent.withValues(alpha: 0.6),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(FwzRadius.button.r),
              border: Border.all(color: colors.accent.withValues(alpha: 0.35)),
            ),
            child: Icon(
              PhosphorIconsBold.calendarCheck,
              size: 22.r,
              color: accentInk,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  FwzText.upper(l10n.staffCurrentEventLabel),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: isRtl ? 0 : 0.9,
                    color: colors.ink.withValues(alpha: 0.4),
                  ),
                ),
                SizedBox(height: 4.h),
                if (e == null)
                  const ShimmerBox(width: 150, height: 16, borderRadius: 4)
                else ...[
                  Text(
                    e.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    e.venueName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: onSwitch,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    PhosphorIconsBold.arrowsLeftRight,
                    size: 14.r,
                    color: colors.ink,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    l10n.staffSwitchEvent,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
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
