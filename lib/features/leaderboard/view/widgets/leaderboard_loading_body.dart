import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Cold-load shimmer skeleton for LeaderboardPage.
class LeaderboardLoadingBody extends StatelessWidget {
  const LeaderboardLoadingBody({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      child: Column(
        children: [
          ShimmerBox(
            width: double.infinity,
            height: 76.h,
            borderRadius: context.eventRadius.lg,
          ),
          SizedBox(height: 20.h),
          ShimmerBox(
            width: double.infinity,
            height: 172.h,
            borderRadius: context.eventRadius.lg,
          ),
          SizedBox(height: 12.h),
          for (var i = 0; i < 6; i++) ...[
            ShimmerBox(
              width: double.infinity,
              height: 60.h,
              borderRadius: context.eventRadius.lg,
            ),
            SizedBox(height: 10.h),
          ],
        ],
      ),
    );
  }
}
