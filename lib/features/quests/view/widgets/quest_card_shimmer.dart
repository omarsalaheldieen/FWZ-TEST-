import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// QuestCard-shaped skeleton (same shell, art tile, title lines and pill),
/// so nothing shifts when data lands. Keep in sync with QuestCard.
class QuestCardShimmer extends StatelessWidget {
  const QuestCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: context.eventColors.bgSurface,
        border: Border.all(color: context.eventColors.borderDefault),
        borderRadius: context.eventRadii.xl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // QuestCard's 48×48 art tile
          ShimmerBox(
            width: 48.r,
            height: 48.r,
            borderRadius: context.eventRadius.lg,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ShimmerBox(width: 140.w, height: 16.h, borderRadius: context.eventRadius.sm),
                SizedBox(height: 8.h),
                ShimmerBox(width: 90.w, height: 12.h, borderRadius: context.eventRadius.sm),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          // Action pill: width between "Scan" and "Claim 200"
          ShimmerBox(
            width: 96.w,
            height: 33.h,
            borderRadius: context.eventRadius.md,
          ),
        ],
      ),
    );
  }
}
