import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:material_ui/material_ui.dart';

/// Raffle-picker list (`_RaffleListView`) — a handful of tile-sized rows.
class RaffleDrawListShimmer extends StatelessWidget {
  const RaffleDrawListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShimmerBox(width: 120.w, height: 16.h, borderRadius: 4),
          SizedBox(height: 12.h),
          for (int i = 0; i < 4; i++) ...[
            ShimmerBox(width: double.infinity, height: 56.h, borderRadius: 12),
            SizedBox(height: 8.h),
          ],
        ],
      ),
    );
  }
}

/// Pool tab (search bar + draw CTA card + member rows).
class RaffleDrawPoolShimmer extends StatelessWidget {
  const RaffleDrawPoolShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShimmerBox(width: double.infinity, height: 48.h, borderRadius: 12),
        SizedBox(height: 16.h),
        ShimmerBox(width: double.infinity, height: 90.h, borderRadius: 12),
        SizedBox(height: 16.h),
        ShimmerBox(width: 100.w, height: 14.h, borderRadius: 4),
        SizedBox(height: 12.h),
        for (int i = 0; i < 4; i++) ...[
          ShimmerBox(width: double.infinity, height: 56.h, borderRadius: 12),
          SizedBox(height: 8.h),
        ],
      ],
    );
  }
}

/// Cards ("Winners List") tab — grouped-row shape.
class RaffleDrawCardsShimmer extends StatelessWidget {
  const RaffleDrawCardsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int group = 0; group < 2; group++) ...[
          ShimmerBox(width: 140.w, height: 14.h, borderRadius: 4),
          SizedBox(height: 8.h),
          for (int i = 0; i < 3; i++) ...[
            ShimmerBox(width: double.infinity, height: 44.h, borderRadius: 12),
            SizedBox(height: 8.h),
          ],
          SizedBox(height: 8.h),
        ],
      ],
    );
  }
}
