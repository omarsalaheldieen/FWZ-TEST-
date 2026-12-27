import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Skeleton mirroring OrderDetailContent; only the placeholder blocks
/// sweep.
class OrderDetailShimmer extends StatelessWidget {
  const OrderDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final panelR = appPanelRadius(context).r;

    Widget box({
      required Color fill,
      required Color line,
      required double r,
      required Widget child,
    }) => Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: line),
      ),
      child: child,
    );

    Widget row() => Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Row(
        children: [
          ShimmerBox(
            width: 100.w,
            height: 14.h,
            borderRadius: context.eventRadii.pxOr(EventRadiusToken.sm, fwz: 4),
          ),
          const Spacer(),
          ShimmerBox(
            width: 90.w,
            height: 14.h,
            borderRadius: context.eventRadii.pxOr(EventRadiusToken.sm, fwz: 4),
          ),
        ],
      ),
    );

    Widget line() => box(
      fill: context.eventColorOr((p) => p.bgSurfaceRaised, fwz: () => c.tile),
      line: context.eventColorOr(
        (p) => p.borderSubtle,
        fwz: () => c.tileBorder,
      ),
      r: 16.r,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(
                  width: 56.w,
                  height: 18.h,
                  borderRadius: context.eventRadii.pxOr(
                    EventRadiusToken.full,
                    fwz: 999,
                  ),
                ),
                SizedBox(height: 6.h),
                ShimmerBox(
                  width: 150.w,
                  height: 15.h,
                  borderRadius: context.eventRadii.pxOr(
                    EventRadiusToken.sm,
                    fwz: 4,
                  ),
                ),
                SizedBox(height: 6.h),
                ShimmerBox(
                  width: 120.w,
                  height: 11.h,
                  borderRadius: context.eventRadii.pxOr(
                    EventRadiusToken.sm,
                    fwz: 4,
                  ),
                ),
              ],
            ),
          ),
          ShimmerBox(
            width: 60.w,
            height: 15.h,
            borderRadius: context.eventRadii.pxOr(EventRadiusToken.sm, fwz: 4),
          ),
        ],
      ),
    );

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          box(
            fill: context.eventColorOr(
              (p) => p.bgSurfaceRaised,
              fwz: () => c.tile,
            ),
            line: context.eventColorOr(
              (p) => p.borderSubtle,
              fwz: () => c.tileBorder,
            ),
            r: context.eventRadii.valueOr(EventRadiusToken.lg, fwz: 16),
            child: ShimmerBox(
              width: 180.w,
              height: 15.h,
              borderRadius: context.eventRadii.pxOr(
                EventRadiusToken.sm,
                fwz: 4,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          box(
            fill: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
            line: context.eventColorOr(
              (p) => p.borderDefault,
              fwz: () => c.panelBorder,
            ),
            r: panelR,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(
                  width: 100.w,
                  height: 11.h,
                  borderRadius: context.eventRadii.pxOr(
                    EventRadiusToken.sm,
                    fwz: 4,
                  ),
                ),
                row(),
                row(),
                row(),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          ShimmerBox(
            width: 90.w,
            height: 11.h,
            borderRadius: context.eventRadii.pxOr(EventRadiusToken.sm, fwz: 4),
          ),
          SizedBox(height: 8.h),
          line(),
          SizedBox(height: 8.h),
          line(),
          SizedBox(height: 16.h),
          box(
            fill: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
            line: context.eventColorOr(
              (p) => p.borderDefault,
              fwz: () => c.panelBorder,
            ),
            r: panelR,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(
                  width: 130.w,
                  height: 11.h,
                  borderRadius: context.eventRadii.pxOr(
                    EventRadiusToken.sm,
                    fwz: 4,
                  ),
                ),
                row(),
                row(),
                SizedBox(height: 16.h),
                ShimmerBox(
                  width: double.infinity,
                  height: 28.h,
                  borderRadius: context.eventRadii.pxOr(
                    EventRadiusToken.sm,
                    fwz: 6,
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
