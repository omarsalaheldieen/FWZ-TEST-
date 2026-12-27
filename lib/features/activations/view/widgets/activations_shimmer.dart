import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Skeleton for the Activations page (hero card + grid).
class ActivationsListShimmer extends StatelessWidget {
  const ActivationsListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(width: 120.w, height: 16.h, borderRadius: context.eventRadius.sm),
        SizedBox(height: 12.h),
        ShimmerBox(width: double.infinity, height: 193.h, borderRadius: context.eventRadius.xxl),
        SizedBox(height: 24.h),
        ShimmerBox(width: 140.w, height: 16.h, borderRadius: context.eventRadius.sm),
        SizedBox(height: 12.h),
        for (int i = 0; i < 3; i++) ...[
          Row(
            children: [
              Expanded(
                child: ShimmerBox(
                  width: double.infinity,
                  height: 242.h,
                  borderRadius: context.eventRadius.xl,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ShimmerBox(
                  width: double.infinity,
                  height: 242.h,
                  borderRadius: context.eventRadius.xl,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
        ],
      ],
    );
  }
}
