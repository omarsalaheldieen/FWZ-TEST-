import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// One tile of the Account grid.
class ProfileAccountItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badgeCount;

  const ProfileAccountItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
  });
}

/// Two-column grid of 124-tall account cards.
class ProfileAccountGrid extends StatelessWidget {
  final List<ProfileAccountItem> items;
  final Color border;

  const ProfileAccountGrid({
    super.key,
    required this.items,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final gap = 12.w;
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      if (i > 0) rows.add(SizedBox(height: 12.h));
      rows.add(
        Row(
          children: [
            Expanded(
              child: _Card(item: items[i], border: border),
            ),
            SizedBox(width: gap),
            Expanded(
              child: i + 1 < items.length
                  ? _Card(item: items[i + 1], border: border)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }
    return Column(children: rows);
  }
}

class _Card extends StatelessWidget {
  final ProfileAccountItem item;
  final Color border;

  const _Card({required this.item, required this.border});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = context.eventColorOr(
      (p) => p.actionPrimaryBg,
      fwz: () => Theme.of(context).colorScheme.primary,
    );
    final radius = context.eventRadii.or(EventRadiusToken.xl, fwz: 16);

    return Material(
      color: context.eventColorOr(
        (p) => p.bgSurface,
        fwz: () => context.appColors.card,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.onTap,
        child: SizedBox(
          height: 124.h,
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44.r,
                      height: 44.r,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.15),
                        borderRadius: context.eventRadii.or(
                          EventRadiusToken.lg,
                          fwz: 12,
                        ),
                      ),
                      child: PhosphorIcon(
                        item.icon,
                        size: 24.r,
                        color: primary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.eventText.or(
                        EventTextKind.labelLg,
                        fwz: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          height: 20 / 15,
                        ),
                      ),
                    ),
                  ],
                ),
                if (item.badgeCount > 0)
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: Container(
                      constraints: BoxConstraints(minWidth: 22.r),
                      height: 22.r,
                      padding: EdgeInsets.symmetric(horizontal: 7.w),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: context.eventColorOr(
                          (p) => p.actionPrimaryBg,
                          fwz: () => context.appColors.accent,
                        ),
                        borderRadius: context.eventRadii.or(
                          EventRadiusToken.full,
                          fwz: 999,
                        ),
                      ),
                      child: Text(
                        item.badgeCount > 99 ? '99+' : '${item.badgeCount}',
                        style: context.eventText
                            .or(
                              EventTextKind.labelMd,
                              fwz: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: context.eventColorOr(
                                  (p) => p.textOnPrimary,
                                  fwz: () => context.appColors.onAccent,
                                ),
                              ),
                            )
                            ?.copyWith(
                              color: context.eventColorOr(
                                (p) => p.textOnPrimary,
                                fwz: () => context.appColors.onAccent,
                              ),
                            ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
