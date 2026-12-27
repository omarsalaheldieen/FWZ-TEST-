import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer sweep in the active theme's skeleton colours. Wrap a whole
/// skeleton layout in one [AppShimmer] so every block moves in sync.
class AppShimmer extends StatelessWidget {
  final Widget child;

  const AppShimmer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Shimmer.fromColors(
      baseColor: context.eventColorOr((p) => p.shimmerBase, fwz: () => colors.shimmerBase),
      highlightColor: context.eventColorOr((p) => p.shimmerHighlight, fwz: () => colors.shimmerHighlight),
      period: const Duration(milliseconds: 1200),
      child: child,
    );
  }
}

/// One skeleton block for use inside an [AppShimmer] (no sweep of its own).
/// Sizes are design units (scaled); `double.infinity` width fills.
class ShimmerBlock extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBlock({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width == double.infinity ? double.infinity : width.w,
      height: height.h,
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.shimmerBase, fwz: () => context.appColors.shimmerBase),
        borderRadius: BorderRadius.circular(borderRadius.r),
      ),
    );
  }
}

/// Stand-alone shimmer skeleton block (its own sweep); pass
/// `double.infinity` width to fill. Sizes are design units (scaled).
class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ShimmerBlock(
        width: width,
        height: height,
        borderRadius: borderRadius,
      ),
    );
  }
}
