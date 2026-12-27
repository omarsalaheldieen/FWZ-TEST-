import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Page header: back button, uppercase title and optional trailing pill on
/// one row, optional subtitle below. Follows the open theme.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onBack,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// Defaults to popping the route.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 36.r,
            child: Row(
              children: [
                GestureDetector(
                  onTap: onBack ?? () => Navigator.of(context).maybePop(),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 34.r,
                    height: 34.r,
                    decoration: BoxDecoration(
                      borderRadius: context.eventRadii.or(
                        EventRadiusToken.full,
                        fwz: 999,
                      ),
                      border: Border.all(
                        color: context.eventColorOr(
                          (p) => p.borderStrong,
                          fwz: () => c.borderStrong,
                        ),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: PhosphorIcon(
                        PhosphorIconsBold.arrowLeft,
                        size: 18.r,
                        color: context.eventColorOr(
                          (p) => p.textPrimary,
                          fwz: () => c.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.eventText
                        .or(
                          EventTextKind.displayMd,
                          fwz: theme.textTheme.displaySmall?.copyWith(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                            color: context.eventColorOr(
                              (p) => p.textPrimary,
                              fwz: () => c.ink,
                            ),
                          ),
                        )
                        ?.copyWith(
                          color: context.eventColorOr(
                            (p) => p.textPrimary,
                            fwz: () => c.ink,
                          ),
                        ),
                  ),
                ),
                if (trailing != null) ...[SizedBox(width: 8.w), trailing!],
              ],
            ),
          ),
          if (subtitle != null) ...[
            SizedBox(height: 8.h),
            Text(
              subtitle!,
              style: context.eventText
                  .or(
                    EventTextKind.bodySm,
                    fwz: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 13.sp,
                      height: 1.4,
                      color: context.eventColorOr(
                        (p) => p.textSecondary,
                        fwz: () => c.inkMuted,
                      ),
                    ),
                  )
                  ?.copyWith(
                    color: context.eventColorOr(
                      (p) => p.textSecondary,
                      fwz: () => c.inkMuted,
                    ),
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Outlined pill for a header action (e.g. "Mark all read").
class AppHeaderPill extends StatelessWidget {
  const AppHeaderPill({
    super.key,
    required this.label,
    required this.icon,
    this.onTap,
    this.isLoading = false,
  });

  final String label;
  final IconData icon;

  /// Null shows the pill dimmed and inert.
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final enabled = onTap != null && !isLoading;

    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 36.r,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
            borderRadius: context.eventRadii.or(
              EventRadiusToken.full,
              fwz: 999,
            ),
            border: Border.all(
              color: context.eventColorOr(
                (p) => p.borderStrong,
                fwz: () => c.borderStrong,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading)
                SizedBox(
                  width: 14.r,
                  height: 14.r,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      context.eventColorOr(
                        (p) => p.textAccent,
                        fwz: () => c.brand,
                      ),
                    ),
                  ),
                )
              else
                PhosphorIcon(
                  icon,
                  size: 18.r,
                  color: context.eventColorOr(
                    (p) => p.textAccent,
                    fwz: () => c.brand,
                  ),
                ),
              SizedBox(width: 6.w),
              Text(
                appButtonLabel(context, label),
                style: appButtonTextStyle(
                  context,
                  color: context.eventColorOr(
                    (p) => p.textPrimary,
                    fwz: () => c.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Button/pill label: uppercase in FWZ (its buttons are caps), as-is in
/// event themes.
String appButtonLabel(BuildContext context, String label) =>
    context.appColors.isFwz ? label.toUpperCase() : label;

/// Small button text on the headline face (italic in FWZ, upright in
/// event themes).
TextStyle? appButtonTextStyle(BuildContext context, {required Color color}) {
  final isRtl = Directionality.of(context) == TextDirection.rtl;
  final isFwz = context.appColors.isFwz;
  return context.eventText
      .or(
        EventTextKind.buttonSm,
        fwz: Theme.of(context).textTheme.displaySmall?.copyWith(
          fontSize: (isFwz ? 12 : 13).sp,
          fontWeight: FontWeight.w700,
          height: 1.2,
          letterSpacing: isRtl || !isFwz ? 0 : 0.5,
          color: color,
        ),
      )
      ?.copyWith(color: color);
}

/// Section card radius (design px): 16 in FWZ, the theme's `xl` in events.
double appPanelRadius(BuildContext context) =>
    context.appColors.isFwz ? 16 : context.eventRadius.xl;
