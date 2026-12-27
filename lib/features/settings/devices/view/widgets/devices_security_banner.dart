import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Info-tinted "session security" banner.
class DevicesSecurityBanner extends StatelessWidget {
  const DevicesSecurityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = context.appColors;

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.statusInfoFg, fwz: () => c.info).withValues(alpha: 0.14),
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 16),
        border: Border.all(color: context.eventColorOr((p) => p.statusInfoFg, fwz: () => c.info).withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32.r,
            height: 32.r,
            decoration: BoxDecoration(
              color: context.eventColorOr((p) => p.statusInfoFg, fwz: () => c.info).withValues(alpha: 0.16),
              borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 10),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsRegular.info,
                size: 18.r,
                color: context.eventColorOr((p) => p.statusInfoFg, fwz: () => c.info),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.devicesSecurityTitle,
                  style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink),
                  ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink)),
                ),
                SizedBox(height: 2.h),
                Text(
                  l10n.devicesSecurityDesc,
                  style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    height: 1.4,
                    color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted),
                  ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
