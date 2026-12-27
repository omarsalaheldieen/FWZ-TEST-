import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Skeleton matching ActivationDetailContent's layout.
class ActivationDetailShimmer extends StatelessWidget {
  const ActivationDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tier chip
          ShimmerBox(
            width: 64.w,
            height: 18.h,
            borderRadius: context.eventRadii.px(EventRadiusToken.full),
          ),
          SizedBox(height: 8.h),
          // Title
          ShimmerBox(
            width: 220.w,
            height: 34.h,
            borderRadius: context.eventRadius.sm,
          ),
          SizedBox(height: 12.h),
          // Description (2 lines)
          ShimmerBox(width: double.infinity, height: 14.h, borderRadius: context.eventRadius.sm),
          SizedBox(height: 6.h),
          ShimmerBox(width: 220.w, height: 14.h, borderRadius: context.eventRadius.sm),
          SizedBox(height: 16.h),

          // Points card — one bulk block
          ShimmerBox(
            width: double.infinity,
            height: 88.h,
            borderRadius: context.eventRadius.xl,
          ),
          SizedBox(height: 12.h),

          // Capacity card — one bulk block
          ShimmerBox(
            width: double.infinity,
            height: 44.h,
            borderRadius: context.eventRadius.lg,
          ),
          SizedBox(height: 20.h),

          // Join Requirements title + card of 3 icon+text rows
          ShimmerBox(width: 160.w, height: 20.h, borderRadius: context.eventRadius.sm),
          SizedBox(height: 10.h),
          _CardShell(
            radius: context.eventRadius.lg,
            padding: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < 3; i++)
                  Padding(
                    padding: EdgeInsets.only(bottom: i == 2 ? 0 : 10.h),
                    child: Row(
                      children: [
                        const _IconDot(),
                        SizedBox(width: 6.w),
                        ShimmerBox(
                          width: 150.w - (i * 20.w),
                          height: 12.h,
                          borderRadius: context.eventRadius.sm,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 20.h),

          // Sponsors row (space-between, 4 logos)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBox(width: 45.w, height: 22.h, borderRadius: context.eventRadius.sm),
              ShimmerBox(width: 31.w, height: 22.h, borderRadius: context.eventRadius.sm),
              ShimmerBox(width: 28.w, height: 22.h, borderRadius: context.eventRadius.sm),
              ShimmerBox(width: 52.w, height: 22.h, borderRadius: context.eventRadius.sm),
            ],
          ),
          SizedBox(height: 20.h),

          // Info note, in _InfoNote's real colours
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: context.eventColors.statusInfoBg,
              borderRadius: context.eventRadii.xl,
              border: Border.all(color: context.eventColors.statusInfoBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(
                  width: 44.w,
                  height: 44.h,
                  borderRadius: context.eventRadius.md,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(
                        width: double.infinity,
                        height: 12.h,
                        borderRadius: context.eventRadius.sm,
                      ),
                      SizedBox(height: 6.h),
                      ShimmerBox(
                        width: 160.w,
                        height: 12.h,
                        borderRadius: context.eventRadius.sm,
                      ),
                    ],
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

// Card shell (mirrors _InfoCard's shape/border)
class _CardShell extends StatelessWidget {
  final Widget child;
  final double? radius;
  final double padding;
  const _CardShell({required this.child, this.radius, this.padding = 16});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: padding.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: context.eventColors.bgSurfaceRaised,
        border: Border.all(color: context.eventColors.borderSubtle),
        borderRadius: BorderRadius.circular(
          (radius ?? context.eventRadius.xl).r,
        ),
      ),
      child: child,
    );
  }
}

// Icon-sized shimmer dot
class _IconDot extends StatelessWidget {
  const _IconDot();

  @override
  Widget build(BuildContext context) {
    return ShimmerBox(width: 16.w, height: 16.h, borderRadius: context.eventRadius.sm);
  }
}
