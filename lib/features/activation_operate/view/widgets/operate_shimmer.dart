import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:material_ui/material_ui.dart';

/// Skeleton while the assigned activations load.
class OperateShimmer extends StatelessWidget {
  const OperateShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShimmerBox(width: double.infinity, height: 46.h, borderRadius: 12),
          SizedBox(height: 12.h),
          ShimmerBox(width: double.infinity, height: 92.h, borderRadius: 12),
          SizedBox(height: 12.h),
          for (int i = 0; i < 3; i++) ...[
            ShimmerBox(width: double.infinity, height: 76.h, borderRadius: 12),
            SizedBox(height: 12.h),
          ],
        ],
      ),
    );
  }
}

/// Participant-card skeletons while the roster loads.
class OperateListShimmer extends StatelessWidget {
  const OperateListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < 3; i++) ...[
          ShimmerBox(width: double.infinity, height: 76.h, borderRadius: 12),
          SizedBox(height: 12.h),
        ],
      ],
    );
  }
}
