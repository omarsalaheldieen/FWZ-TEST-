import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/core/app/providers/leaderboard_provider.dart';
import 'package:fwz/features/leaderboard/view/widgets/leaderboard_header.dart';
import 'package:fwz/features/leaderboard/view/widgets/leaderboard_loading_body.dart';
import 'package:fwz/features/leaderboard/view/widgets/leaderboard_me_summary_card.dart';
import 'package:fwz/features/leaderboard/view/widgets/leaderboard_podium.dart';
import 'package:fwz/features/leaderboard/view/widgets/leaderboard_ranked_rows.dart';
import 'package:fwz/features/leaderboard/view_model/leaderboard_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Full leaderboard page (fixed dark style): podium, ranked rows and a
/// pinned "me" card, kept live via the leaderboard socket room.
class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  late final LeaderboardViewModel _vm;

  @override
  void initState() {
    super.initState();
    // Construction calls watch() + load().
    _vm = LeaderboardViewModel(provider: context.read<LeaderboardProvider>());
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: const _LeaderboardView(),
    );
  }
}

class _LeaderboardView extends StatelessWidget {
  const _LeaderboardView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LeaderboardViewModel>();
    final displayItems = vm.displayItems;

    return Scaffold(
      body: AppSafeArea(
        child: Column(
          children: [
            LeaderboardHeader(
              hasData: vm.hasData,
              lastUpdatedAt: vm.lastUpdatedAt,
            ),
            Expanded(
              child: !vm.hasData
                  ? const LeaderboardLoadingBody()
                  : FwzRefreshWrapper(
                      onRefresh: vm.load,
                      child: CustomScrollView(
                        physics: const ClampingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 15.h),
                                  // An empty board keeps this layout,
                                  // padded with "TBD" rows.
                                  LeaderboardPodium(items: displayItems),
                                  SizedBox(height: 12.h),
                                ],
                              ),
                            ),
                          ),
                          if (displayItems.length > 3)
                            LeaderboardRankedRowsSliver(
                              items: displayItems,
                              me: vm.me,
                            ),
                          if (vm.meNeedsPinnedCard)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  16.w,
                                  12.h,
                                  16.w,
                                  0,
                                ),
                                child: LeaderboardMeSummaryCard(me: vm.me!),
                              ),
                            ),
                          SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
