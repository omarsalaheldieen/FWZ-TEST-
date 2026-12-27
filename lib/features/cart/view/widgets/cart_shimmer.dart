import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

class CartItemShimmer extends StatelessWidget {
  const CartItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final base = context.eventColors.shimmerBase;
    final highlight = context.eventColors.shimmerHighlight;

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        padding: EdgeInsets.fromLTRB(12.w, 12.h, 14.w, 15.h),
        decoration: BoxDecoration(
          border: Border.all(color: context.eventColors.borderDefault, width: 1),
          borderRadius: context.eventRadii.xl,
          color: context.eventColors.shimmerBase,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50.r,
              height: 50.r,
              decoration: BoxDecoration(
                color: base,
                borderRadius: context.eventRadii.lg,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 14.h,
                          decoration: BoxDecoration(
                            color: base,
                            borderRadius: context.eventRadii.sm,
                          ),
                        ),
                      ),
                      SizedBox(width: 24.w),
                      Container(
                        width: 50.w,
                        height: 14.h,
                        decoration: BoxDecoration(
                          color: base,
                          borderRadius: context.eventRadii.sm,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Container(
                        width: 16.r,
                        height: 16.r,
                        decoration: BoxDecoration(
                          color: base,
                          borderRadius: context.eventRadii.sm,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Container(
                        width: 60.w,
                        height: 12.h,
                        decoration: BoxDecoration(
                          color: base,
                          borderRadius: context.eventRadii.sm,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 73.w,
                        height: 26.h,
                        decoration: BoxDecoration(
                          color: base,
                          borderRadius: context.eventRadii.md,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
