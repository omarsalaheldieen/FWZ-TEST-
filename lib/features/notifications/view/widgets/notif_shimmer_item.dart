import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Skeleton matching the notification card: icon circle, title bar, two
/// body lines and an action pill.
class NotifShimmerItem extends StatelessWidget {
  const NotifShimmerItem({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;

    return Container(
      // Horizontal only, like NotificationCardWidget
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
        borderRadius: BorderRadius.circular(appPanelRadius(context).r),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.borderDefault,
            fwz: () => c.panelBorder,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(
            width: 40.r,
            height: 40.r,
            borderRadius: context.eventRadii.pxOr(
              EventRadiusToken.full,
              fwz: 999,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ShimmerBox(
                      width: 140.w,
                      height: 14.h,
                      borderRadius: context.eventRadii.pxOr(
                        EventRadiusToken.sm,
                        fwz: 4,
                      ),
                    ),
                    const Spacer(),
                    ShimmerBox(
                      width: 40.w,
                      height: 10.h,
                      borderRadius: context.eventRadii.pxOr(
                        EventRadiusToken.sm,
                        fwz: 4,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                ShimmerBox(
                  width: double.infinity,
                  height: 12.h,
                  borderRadius: context.eventRadii.pxOr(
                    EventRadiusToken.sm,
                    fwz: 4,
                  ),
                ),
                SizedBox(height: 4.h),
                ShimmerBox(
                  width: 180.w,
                  height: 12.h,
                  borderRadius: context.eventRadii.pxOr(
                    EventRadiusToken.sm,
                    fwz: 4,
                  ),
                ),
                SizedBox(height: 12.h),
                ShimmerBox(
                  width: 96.w,
                  height: 32.r,
                  borderRadius: context.eventRadii.pxOr(
                    EventRadiusToken.md,
                    fwz: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
