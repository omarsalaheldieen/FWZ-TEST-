import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Pill filter with a count ("All 2"); filled with the accent when selected.
class StaffEventFilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const StaffEventFilterChip({
    super.key,
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final textColor = isSelected ? colors.onAccent : colors.ink;
    final countColor = isSelected
        ? colors.onAccent
        : colors.ink.withValues(alpha: 0.4);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: FwzMotion.dots,
        curve: FwzMotion.standard,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? colors.accent : colors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: isSelected ? colors.accent : colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              '$count',
              style: theme.textTheme.bodySmall?.copyWith(color: countColor),
            ),
          ],
        ),
      ),
    );
  }
}
