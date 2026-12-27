import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Pill on/off switch in the active theme: accent thumb on an accent tint
/// when on, white thumb on a muted track when off.
class CustomToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  /// Sizes in design units (scaled).
  final double width;
  final double height;
  final double thumbSize;

  const CustomToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 50,
    this.height = 28,
    this.thumbSize = 22,
  });

  static const _duration = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final track = value
        ? context
              .eventColorOr((p) => p.actionPrimaryBg, fwz: () => colors.accent)
              .withValues(alpha: 0.25)
        : context
              .eventColorOr((p) => p.textTertiary, fwz: () => colors.hint)
              .withValues(alpha: 0.3);
    final thumb = value
        ? context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => colors.accent,
          )
        : StaticColors.white;

    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: _duration,
          curve: Curves.easeInOut,
          width: width.w,
          height: height.h,
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height.r),
            color: track,
          ),
          child: AnimatedAlign(
            duration: _duration,
            curve: Curves.easeInOut,
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: AnimatedContainer(
              duration: _duration,
              width: thumbSize.r,
              height: thumbSize.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: thumb,
                boxShadow: [
                  BoxShadow(
                    color: StaticColors.black.withValues(alpha: 0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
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
