import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// One rounded, bordered card holding settings rows split by hairlines.
class ProfileSettingsGroup extends StatelessWidget {
  final List<Widget> children;
  final Color border;

  const ProfileSettingsGroup({
    super.key,
    required this.children,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final radius = context.eventRadii.or(EventRadiusToken.lg, fwz: 16);
    return Container(
      decoration: BoxDecoration(
        color: context.eventColorOr(
          (p) => p.bgSurface,
          fwz: () => context.appColors.card,
        ),
        borderRadius: radius,
        border: Border.all(color: border, width: 1),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: border),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// A 52-tall settings row: line icon, label, optional chip, arrow.
/// Lives inside a [ProfileSettingsGroup].
class ProfileSettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final String? badge;
  final Color? badgeBg;
  final Color? badgeFg;
  final VoidCallback onTap;
  final bool showArrow;

  /// Replaces the chip and arrow (e.g. the dark-mode switch).
  final Widget? trailing;

  const ProfileSettingsTile({
    super.key,
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.onTap,
    this.showArrow = true,
    this.badge,
    this.badgeBg,
    this.badgeFg,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final arrowColor = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => Theme.of(context).colorScheme.onSecondaryContainer,
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 52.h,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              PhosphorIcon(icon, size: 20.r, color: iconColor),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.eventText.or(
                    EventTextKind.bodyMd,
                    fwz: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
              if (trailing != null)
                trailing!
              else ...[
                if (badge != null) ...[
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: context.eventRadii.or(
                        EventRadiusToken.full,
                        fwz: 999,
                      ),
                    ),
                    child: Text(
                      badge!,
                      style: context.eventText
                          .or(
                            EventTextKind.labelMd,
                            fwz: theme.textTheme.labelSmall?.copyWith(
                              color: badgeFg,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.sp,
                            ),
                          )
                          ?.copyWith(color: badgeFg),
                    ),
                  ),
                  SizedBox(width: 12.w),
                ],
                if (showArrow)
                  PhosphorIcon(
                    rtl
                        ? PhosphorIconsRegular.arrowLeft
                        : PhosphorIconsRegular.arrowRight,
                    size: 20.r,
                    color: arrowColor,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
