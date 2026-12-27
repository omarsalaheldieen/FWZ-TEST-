import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_entry_model.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_global_winner_row.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_shimmer.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_states.dart';
import 'package:fwz/features/raffle_draw/view_model/raffle_draw_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// "Winners List" tab: every raffle's drawn entries grouped by prize, a
/// read-only roster that loads the next page near the bottom.
class RaffleDrawWinnersListBody extends StatefulWidget {
  final RaffleDrawViewModel vm;
  const RaffleDrawWinnersListBody({super.key, required this.vm});

  @override
  State<RaffleDrawWinnersListBody> createState() =>
      _RaffleDrawWinnersListBodyState();
}

class _RaffleDrawWinnersListBodyState extends State<RaffleDrawWinnersListBody> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 200.h;
    if (_scrollController.position.pixels >= threshold) {
      widget.vm.loadMoreGlobalWinners();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final l10n = AppLocalizations.of(context)!;
    final labelColor = context.appColors.hint;

    // Every refresh re-shows the full shimmer here, by design
    if (vm.isLoadingGlobalWinners) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        child: RaffleDrawCardsShimmer(),
      );
    }
    if (vm.hasGlobalWinnersError) {
      return RaffleDrawCenteredMessage(
        message: l10n.raffleDrawLoadCardsFailed,
        onRetry: vm.reloadGlobalWinners,
      );
    }
    if (vm.globalWinners.isEmpty) {
      return RaffleDrawEmptyState(message: l10n.raffleDrawEmptyCards);
    }

    final grouped = <String, List<RaffleDrawEntryModel>>{};
    for (final entry in vm.globalWinners) {
      final key = entry.prize?.name ?? '\u2014';
      grouped.putIfAbsent(key, () => []).add(entry);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return FwzRefreshWrapper(
          onRefresh: vm.reloadGlobalWinners,
          color: Theme.of(context).colorScheme.primary,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const ClampingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(20.w, 0.h, 20.w, 24.h),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final group in grouped.entries) ...[
                    Padding(
                      padding: EdgeInsets.only(bottom: 3.h),
                      child: Text(
                        group.key,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontSize: 14.sp,
                              color: labelColor,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                    for (final entry in group.value) ...[
                      RaffleDrawGlobalWinnerRow(entry: entry),
                      SizedBox(height: 8.h),
                    ],
                    SizedBox(height: 8.h),
                  ],
                  // Footer spinner while the next page loads
                  if (vm.isLoadingMoreGlobalWinners)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: Center(
                        child: FwzSpinner(
                          size: 28.r,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
