import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Empty state of every event feature: card with an icon tile, headline,
/// optional body and action. Use [EventEmptyStateList] in scroll pages.
class EventEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? body;

  /// Action button; shown only with [onAction].
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  const EventEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  static const double _gap = 16;

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final hasAction = actionLabel != null && onAction != null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: context.eventRadii.xxl,
        border: Border.all(color: p.borderDefault),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72.r,
            height: 72.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.bgPrimarySubtle,
              borderRadius: context.eventRadii.xxl,
              border: Border.all(color: p.actionPrimaryBg),
            ),
            child: Icon(icon, size: 32.r, color: p.textPrimary),
          ),
          SizedBox(height: _gap.h),
          Semantics(
            header: true,
            child: Text(
              title.toUpperCase(),
              textAlign: TextAlign.center,
              style: context.eventText.or(EventTextKind.titleLg, fwz: theme.textTheme.displaySmall?.copyWith(
                fontSize: 22.sp,
                fontStyle: FontStyle.normal,
                height: 1.05,
                letterSpacing: rtl ? 0 : -0.3,
                color: p.textPrimary,
              ))?.copyWith(color: p.textPrimary),
            ),
          ),
          if (body != null && body!.isNotEmpty) ...[
            SizedBox(height: _gap.h),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                height: 1.45,
                color: p.textSecondary,
              ))?.copyWith(color: p.textSecondary),
            ),
          ],
          if (hasAction) ...[
            SizedBox(height: _gap.h),
            _EmptyStateAction(
              label: actionLabel!,
              icon: actionIcon,
              onTap: onAction!,
            ),
          ],
        ],
      ),
    );
  }
}

/// Outlined secondary button of [EventEmptyState].
class _EmptyStateAction extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  const _EmptyStateAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final radius = context.eventRadii.md;

    return Semantics(
      button: true,
      child: Material(
        color: p.stateHover,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: p.borderStrong, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 52.h,
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20.r, color: p.textPrimary),
                    SizedBox(width: 9.w),
                  ],
                  Flexible(
                    child: Text(
                      label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.eventText.or(EventTextKind.buttonMd, fwz: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontSize: 14.sp,
                        fontStyle: FontStyle.normal,
                        height: 1,
                        letterSpacing: rtl ? 0 : 1.4,
                        color: p.textPrimary,
                      ))?.copyWith(color: p.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// [EventEmptyState] in an always-scrollable list, so pull-to-refresh
/// keeps working on an empty page.
class EventEmptyStateList extends StatelessWidget {
  final EventEmptyState child;
  final EdgeInsetsGeometry? padding;

  const EventEmptyStateList({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: padding ?? EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      children: [child],
    );
  }
}
