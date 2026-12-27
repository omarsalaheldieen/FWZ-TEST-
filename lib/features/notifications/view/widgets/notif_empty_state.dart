import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Empty notifications: brand-tinted icon tile, uppercase "all caught
/// up" headline and a muted line.
class NotifEmptyState extends StatelessWidget {
  const NotifEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = context.appColors;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.fromLTRB(20.w, 28.h, 20.w, 24.h),
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
        borderRadius: BorderRadius.circular(appPanelRadius(context).r),
        border: Border.all(color: context.eventColorOr((p) => p.borderDefault, fwz: () => c.panelBorder)),
      ),
      child: Column(
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              color: context.eventColorOr((p) => p.textAccent, fwz: () => c.brand).withValues(alpha: 0.14),
              borderRadius: context.eventRadii.or(EventRadiusToken.xxl, fwz: 16),
              border: Border.all(color: context.eventColorOr((p) => p.textAccent, fwz: () => c.brand).withValues(alpha: 0.4)),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsFill.megaphone,
                size: 26.r,
                color: context.eventColorOr((p) => p.textAccent, fwz: () => c.brand),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            l10n.notificationsEmpty.toUpperCase(),
            textAlign: TextAlign.center,
            style: context.eventText.or(EventTextKind.titleMd, fwz: theme.textTheme.displaySmall?.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink),
            ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink)),
          ),
          SizedBox(height: 8.h),
          Text(
            l10n.notificationsEmptySubtitle,
            textAlign: TextAlign.center,
            style: context.eventText.or(EventTextKind.bodySmLoose, fwz: theme.textTheme.bodySmall?.copyWith(
              fontSize: 13.sp,
              height: 1.45,
              color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted),
            ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted)),
          ),
        ],
      ),
    );
  }
}
