import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Hub menu tile: icon, label and arrow (like MoreSettingsTile, without a
/// badge).
class TicketsHubTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const TicketsHubTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted);
    final arrowColor = context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: context.eventColorOr((p) => p.bgSurface, fwz: () => theme.colorScheme.secondaryContainer),
          borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
          border: Border.all(color: context.eventColorOr((p) => p.borderDefault, fwz: () => theme.colorScheme.outline), width: 1),
        ),
        child: Row(
          children: [
            PhosphorIcon(icon, size: 20.r, color: iconColor),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                label,
                style: context.eventText.or(EventTextKind.bodyLg, fwz: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 16.sp,
                  letterSpacing: 0,
                  height: 1.4,
                )),
              ),
            ),
            PhosphorIcon(
              PhosphorIconsBold.arrowRight,
              size: 20.r,
              color: arrowColor,
            ),
          ],
        ),
      ),
    );
  }
}
