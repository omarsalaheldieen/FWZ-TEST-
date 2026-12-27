import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Bordered square top-bar icon button with an optional badge count.
class TopBarIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  /// Icon colour override (e.g. the error colour for logout).
  final Color? iconColor;

  /// Corner badge count; 0 hides it, >99 shows "99+".
  final int badgeCount;

  const TopBarIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.iconColor,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    // Event themes: Figma icon button and danger count pill.
    final event = colors.isFwz ? null : context.eventColors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 11),
          border: Border.all(
            color: context.eventColorOr(
              (p) => p.borderStrong,
              fwz: () => theme.colorScheme.outline,
            ),
            width: 1.w,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: PhosphorIcon(
                icon,
                size: 18.r,
                color:
                    iconColor ??
                    context.eventColorOr(
                      (p) => p.textPrimary,
                      fwz: () => colors.navInk,
                    ),
              ),
            ),
            if (badgeCount > 0)
              Positioned(
                top: 4.h,
                right: 6.w,
                child: Container(
                  constraints: BoxConstraints(minWidth: 14.r, minHeight: 14.r),
                  width: badgeCount < 10 ? 14.r : null,
                  padding: badgeCount >= 10
                      ? EdgeInsets.symmetric(horizontal: 4.w)
                      : EdgeInsets.zero,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.eventColorOr(
                      (p) => p.statusDangerBg,
                      fwz: () => colors.highlight,
                    ),
                    border: event == null
                        ? null
                        : Border.all(color: event.statusDangerBorder),
                    borderRadius: context.eventRadii.or(
                      EventRadiusToken.full,
                      fwz: 7,
                    ),
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    textAlign: TextAlign.center,
                    textHeightBehavior: const TextHeightBehavior(
                      applyHeightToFirstAscent: false,
                      applyHeightToLastDescent: false,
                    ),
                    style: context.eventText
                        .or(
                          EventTextKind.badge,
                          fwz: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 9.sp,
                            height: 1,
                          ),
                        )
                        ?.copyWith(
                          color: context.eventColorOr(
                            (p) => p.statusDangerFg,
                            fwz: () => Colors.white,
                          ),
                        ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
