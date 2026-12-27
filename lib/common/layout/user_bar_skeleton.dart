import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Top-bar user area (avatar + greeting + name) while the stored session is
/// checked at launch.
class UserBarSkeleton extends StatelessWidget {
  const UserBarSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AppShimmer(
        child: Row(
          children: [
            Container(
              width: 48.r,
              height: 48.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.eventColorOr((p) => p.shimmerBase, fwz: () => context.appColors.shimmerBase),
              ),
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const ShimmerBlock(width: 70, height: 12, borderRadius: 6),
                SizedBox(height: 6.h),
                const ShimmerBlock(width: 110, height: 16, borderRadius: 6),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
