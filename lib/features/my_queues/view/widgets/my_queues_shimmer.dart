import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// My Queues loading skeleton mirroring the real card sizes.
class MyQueuesShimmer extends StatelessWidget {
  const MyQueuesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 80.w, height: 14.h, borderRadius: context.eventRadius.sm),
          SizedBox(height: 10.h),
          ShimmerBox(width: double.infinity, height: 132.h, borderRadius: context.eventRadius.xl),
          SizedBox(height: 16.h),
          ShimmerBox(width: 110.w, height: 14.h, borderRadius: context.eventRadius.sm),
          SizedBox(height: 10.h),
          ShimmerBox(width: double.infinity, height: 84.h, borderRadius: context.eventRadius.xl),
          SizedBox(height: 12.h),
          ShimmerBox(width: double.infinity, height: 84.h, borderRadius: context.eventRadius.xl),
          SizedBox(height: 16.h),
          ShimmerBox(width: 100.w, height: 14.h, borderRadius: context.eventRadius.sm),
          SizedBox(height: 10.h),
          for (int i = 0; i < 4; i++) ...[
            ShimmerBox(width: double.infinity, height: 44.h, borderRadius: context.eventRadius.xl),
            SizedBox(height: 10.h),
          ],
        ],
      ),
    );
  }
}
