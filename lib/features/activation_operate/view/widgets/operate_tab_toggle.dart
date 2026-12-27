import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/features/activation_operate/view_model/activation_operate_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Waiting Area / Playing Area segmented toggle.
class OperateTabToggle extends StatelessWidget {
  final OperateTab selected;
  final ValueChanged<OperateTab> onTabSelected;

  const OperateTabToggle({
    super.key,
    required this.selected,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 46.h,
      decoration: BoxDecoration(
        color: context.appColors.background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: context.appColors.border),
      ),
      padding: EdgeInsets.all(3.r),
      child: Row(
        children: [
          _TabButton(
            label: l10n.operateTabWaiting,
            isSelected: selected == OperateTab.waiting,
            isDark: isDark,
            onTap: () => onTabSelected(OperateTab.waiting),
          ),
          SizedBox(width: 4.w),
          _TabButton(
            label: l10n.operateTabPlaying,
            isSelected: selected == OperateTab.playing,
            isDark: isDark,
            onTap: () => onTabSelected(OperateTab.playing),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeBg = Theme.of(context).colorScheme.primary;
    final inactiveBg = isDark ? Colors.transparent : Colors.white;
    // Active text contrasts with the primary fill (inverted per theme).
    final inactiveText = context.appColors.ink;
    final activeText = context.appColors.onAccent;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          height: double.infinity,
          decoration: BoxDecoration(
            color: isSelected ? activeBg : inactiveBg,
            borderRadius: BorderRadius.circular(12.r),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              height: 1,
              color: isSelected ? activeText : inactiveText,
            ),
          ),
        ),
      ),
    );
  }
}
