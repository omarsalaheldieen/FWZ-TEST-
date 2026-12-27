import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Shimmer skeleton matching MyTicketCardWidget.
class MyTicketCardShimmer extends StatelessWidget {
  const MyTicketCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final borderColor = context.eventColorOr((p) => p.borderDefault, fwz: () => c.panelBorder);
    final cardBg = context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel);
    final r = context.eventRadii;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: r.or(EventRadiusToken.xxl, fwz: 24),
      ),
      clipBehavior: Clip.hardEdge,
      child: Padding(
        padding: EdgeInsets.all(8.r),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 100×100 image placeholder
            ShimmerBox(
              width: 100.r,
              height: 100.r,
              borderRadius: r.pxOr(EventRadiusToken.md, fwz: 12),
            ),
            SizedBox(width: 8.w),

            // Right content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                ShimmerBox(
                                  width: 16,
                                  height: 16,
                                  borderRadius: r.pxOr(EventRadiusToken.sm, fwz: 4),
                                ),
                                SizedBox(width: 6.w),
                                ShimmerBox(
                                  width: 70,
                                  height: 12,
                                  borderRadius: r.pxOr(EventRadiusToken.sm, fwz: 4),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            ShimmerBox(
                              width: 130,
                              height: 15,
                              borderRadius: r.pxOr(EventRadiusToken.sm, fwz: 4),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      ShimmerBox(
                        width: 52,
                        height: 20,
                        borderRadius: r.pxOr(EventRadiusToken.full, fwz: 12),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      ShimmerBox(
                        width: 14,
                        height: 14,
                        borderRadius: r.pxOr(EventRadiusToken.sm, fwz: 4),
                      ),
                      SizedBox(width: 6.w),
                      ShimmerBox(
                        width: 110,
                        height: 12,
                        borderRadius: r.pxOr(EventRadiusToken.sm, fwz: 4),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  ShimmerBox(
                    width: double.infinity,
                    height: 32,
                    borderRadius: r.pxOr(EventRadiusToken.md, fwz: 10),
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
