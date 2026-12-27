import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// App bottom navigation bar. With a centre-docked FAB (the QR button),
/// leave a [FwzBottomNavBar.fabGap] in [items] under it.
class FwzBottomNavBar extends StatelessWidget {
  final List<Widget> items;

  const FwzBottomNavBar({super.key, required this.items});

  /// Empty slot under the centre-docked FAB; Expanded so the FAB stays
  /// centred on any width.
  static const Widget fabGap = Expanded(child: SizedBox());

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: context.eventColorOr(
          (p) => p.navBar,
          fwz: () => colors.navBar,
        ),
        border: Border(
          top: BorderSide(
            color: context.eventColorOr((p) => p.borderSubtle, fwz: () => colors.navInk.withValues(alpha: 0.10)),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: context.eventColorOr(
              (p) => ShadowColors.nav,
              fwz: () => colors.navShadow,
            ),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60.h,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
      ),
    );
  }
}

/// One tab of a [FwzBottomNavBar]: icon over label, `navActive` when
/// selected. [isAlert] blinks it red.
class FwzBottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final bool isAlert;

  const FwzBottomNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.isAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final color = isAlert
        ? context.eventColorOr((p) => p.statusDangerFg, fwz: () => colors.danger)
        : context.eventColorOr(
            (p) => isActive ? p.textAccent : p.textTertiary,
            fwz: () => isActive
                ? colors.navActive
                : colors.navInk.withValues(alpha: 0.50),
          );

    final iconWidget = PhosphorIcon(icon, size: 22.r, color: color);

    return Expanded(
      child: Semantics(
        button: true,
        selected: isActive,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              isAlert ? _PulsingRedGlow(child: iconWidget) : iconWidget,
              SizedBox(height: 3.h),
              Text(
                label,
                style: context.eventText.or(EventTextKind.badgeWide, fwz: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 10.sp,
                  height: 1,
                ))?.copyWith(color: color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Alert beacon: one controller drives the blink and the glow in sync.
class _PulsingRedGlow extends StatefulWidget {
  final Widget child;

  const _PulsingRedGlow({required this.child});

  @override
  State<_PulsingRedGlow> createState() => _PulsingRedGlowState();
}

class _PulsingRedGlowState extends State<_PulsingRedGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          padding: EdgeInsets.all(4.r),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: context
                    .eventColorOr(
                      (p) => p.statusDangerFg,
                      fwz: () => AppColors.error,
                    )
                    .withValues(alpha: 0.15 + (0.35 * t)),
                blurRadius: 6 + (10 * t),
                spreadRadius: 1 + (2 * t),
              ),
            ],
          ),
          // Dims to 0.35, never 0, so the icon stays legible while blinking.
          child: Opacity(opacity: 0.35 + (0.65 * t), child: child),
        );
      },
      child: widget.child,
    );
  }
}
