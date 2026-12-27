import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Orders empty or load-failed panel: icon tile, uppercase headline,
/// muted line, optional Retry.
class OrdersMessage extends StatelessWidget {
  const OrdersMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.tone,
    this.retryLabel,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String? message;

  /// Icon tint; defaults to the brand colour.
  final Color? tone;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final t = tone ?? context.eventColorOr((p) => p.textAccent, fwz: () => c.brand);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 28.h, 20.w, 24.h),
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
        borderRadius: BorderRadius.circular(appPanelRadius(context).r),
        border: Border.all(color: context.eventColorOr((p) => p.borderDefault, fwz: () => c.panelBorder)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              color: t.withValues(alpha: 0.14),
              borderRadius: context.eventRadii.or(EventRadiusToken.xxl, fwz: 16),
              border: Border.all(color: t.withValues(alpha: 0.4)),
            ),
            child: Center(
              child: PhosphorIcon(icon, size: 26.r, color: t),
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            title.toUpperCase(),
            textAlign: TextAlign.center,
            style: context.eventText.or(EventTextKind.titleMd, fwz: theme.textTheme.displaySmall?.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink),
            ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink)),
          ),
          if (message != null) ...[
            SizedBox(height: 8.h),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: context.eventText.or(EventTextKind.bodySmLoose, fwz: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13.sp,
                height: 1.45,
                color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted),
              ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted)),
            ),
          ],
          if (retryLabel != null && onRetry != null) ...[
            SizedBox(height: 20.h),
            GestureDetector(
              onTap: onRetry,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: double.infinity,
                height: 48.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
                  borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
                  border: Border.all(color: context.eventColorOr((p) => p.borderStrong, fwz: () => c.borderStrong)),
                ),
                child: Text(
                  appButtonLabel(context, retryLabel!),
                  style: appButtonTextStyle(context, color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
