import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Prizes skeleton matching the real layout (search, points card, banner,
/// 2-col grid) in the theme's skeleton colours.
class PrizesShimmer extends StatelessWidget {
  /// How many placeholder cards to draw. 6 fills a typical viewport
  /// without overdrawing on a short one.
  final int cardCount;

  const PrizesShimmer({super.key, this.cardCount = 6});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: AppShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBlock(
              width: double.infinity,
              height: 48,
              borderRadius: context.eventRadius.md,
            ),
            SizedBox(height: 16.h),
            ShimmerBlock(
              width: double.infinity,
              height: 83,
              borderRadius: context.eventRadius.xl,
            ),
            SizedBox(height: 16.h),
            ShimmerBlock(
              width: double.infinity,
              height: 58,
              borderRadius: context.eventRadius.xl,
            ),
            SizedBox(height: 24.h),
            ShimmerBlock(
              width: 130,
              height: 12,
              borderRadius: context.eventRadius.sm,
            ),
            SizedBox(height: 12.h),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: cardCount,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16.h,
                crossAxisSpacing: 16.w,
                // Same aspect as the real tile (171×205)
                childAspectRatio: 171 / 205,
              ),
              itemBuilder: (_, _) => ShimmerBlock(
                width: double.infinity,
                height: 205,
                borderRadius: context.eventRadius.xl,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
