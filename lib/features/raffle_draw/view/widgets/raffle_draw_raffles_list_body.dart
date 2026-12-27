import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_raffle_tile.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_shimmer.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_states.dart';
import 'package:fwz/features/raffle_draw/view_model/raffle_draw_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// "Raffles List" tab body: the searchable raffle picker.
class RaffleDrawRafflesListBody extends StatelessWidget {
  final RaffleDrawViewModel vm;
  final ValueChanged<RaffleModel> onOpenRaffle;
  const RaffleDrawRafflesListBody({
    super.key,
    required this.vm,
    required this.onOpenRaffle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Refresh re-shows the full shimmer here too (like the Winners tab)
    if (vm.isLoadingRaffles) return const RaffleDrawListShimmer();
    if (vm.hasRafflesError) {
      return RaffleDrawCenteredMessage(
        message: l10n.raffleDrawLoadRafflesFailed,
        onRetry: vm.retryLoadRaffles,
      );
    }
    // An empty catalog and an empty search get different messages
    if (vm.filteredRaffles.isEmpty) {
      return RaffleDrawCenteredMessage(
        message: vm.raffles.isEmpty
            ? l10n.raffleDrawNoRaffles
            : l10n.raffleDrawRafflesSearchEmpty,
      );
    }

    return FwzRefreshWrapper(
      onRefresh: vm.retryLoadRaffles,
      color: Theme.of(context).colorScheme.primary,
      child: ListView(
        physics: const ClampingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(20.w, 0.h, 20.w, 16.h),
        children: [
          for (final r in vm.filteredRaffles) ...[
            RaffleDrawRaffleTile(raffle: r, onTap: () => onOpenRaffle(r)),
            SizedBox(height: 8.h),
          ],
        ],
      ),
    );
  }
}
