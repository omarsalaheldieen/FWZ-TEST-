import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Skeleton list mirroring OrderCard; the tile itself is static.
class OrdersShimmer extends StatelessWidget {
  const OrdersShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.only(top: 24.h),
      itemCount: 6,
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (_, _) => const _ShimmerCard(),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: context.eventColorOr(
          (p) => p.bgSurfaceRaised,
          fwz: () => c.tile,
        ),
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 16),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.borderSubtle,
            fwz: () => c.tileBorder,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                  width: 130.w,
                  height: 11.h,
                  borderRadius: context.eventRadii.pxOr(
                    EventRadiusToken.sm,
                    fwz: 4,
                  ),
                ),
                SizedBox(height: 10.h),
                ShimmerBox(
                  width: 80.w,
                  height: 22.h,
                  borderRadius: context.eventRadii.pxOr(
                    EventRadiusToken.full,
                    fwz: 999,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          ShimmerBox(
            width: 64.w,
            height: 16.h,
            borderRadius: context.eventRadii.pxOr(EventRadiusToken.sm, fwz: 4),
          ),
        ],
      ),
    );
  }
}
