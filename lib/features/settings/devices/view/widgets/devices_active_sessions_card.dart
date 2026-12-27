import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// "Active sessions" panel with a brand-tinted icon tile and the count.
class DevicesActiveSessionsCard extends StatelessWidget {
  final int sessionCount;

  const DevicesActiveSessionsCard({super.key, required this.sessionCount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
        borderRadius: BorderRadius.circular(appPanelRadius(context).r),
        border: Border.all(color: context.eventColorOr((p) => p.borderDefault, fwz: () => c.panelBorder)),
      ),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: context.eventColorOr((p) => p.textAccent, fwz: () => c.brand).withValues(alpha: 0.14),
              borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 12),
              border: Border.all(color: context.eventColorOr((p) => p.textAccent, fwz: () => c.brand).withValues(alpha: 0.3)),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsRegular.devices,
                size: 22.r,
                color: context.eventColorOr((p) => p.textAccent, fwz: () => c.brand),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.devicesActiveSessionsLabel,
                style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink),
                ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink)),
              ),
              SizedBox(height: 2.h),
              Text(
                '$sessionCount',
                style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12.sp,
                  color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted),
                ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
