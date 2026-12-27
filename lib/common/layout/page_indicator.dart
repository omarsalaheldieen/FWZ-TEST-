import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:material_ui/material_ui.dart';

class PageIndicator extends StatelessWidget {
  final int count;
  final int activeIndex;

  const PageIndicator({
    super.key,
    required this.count,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Row(
          children: List.generate(count, (index) {
            final isActive = index == activeIndex;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              margin: EdgeInsets.only(right: 6.w),
              height: 6.h,
              width: isActive ? 24.w : 6.w,
              decoration: BoxDecoration(
                color: context.eventColorOr(
                  (p) => isActive ? p.actionPrimaryBg : p.borderSubtle,
                  fwz: () => isActive
                      ? AppColors.accent
                      : AppColors.indicatorInactive,
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
            );
          }),
        ),
      ),
    );
  }
}
