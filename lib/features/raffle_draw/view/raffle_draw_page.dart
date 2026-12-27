import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';
import 'package:fwz/features/raffle_draw/view/raffle_draw_detail_page.dart';
import 'package:fwz/features/raffle_draw/view/raffle_draw_navigation.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_raffles_list_body.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_raffles_search_bar.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_top_toggle.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_winners_list_body.dart';
import 'package:fwz/features/raffle_draw/view_model/raffle_draw_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Raffle-draw staff desk: search, Raffles / Winners toggle; a raffle
/// tap opens [RaffleDrawDetailPage].
class RaffleDrawPage extends StatelessWidget {
  const RaffleDrawPage({super.key});

  @override
  Widget build(BuildContext context) {
    // The router keeps staff on Select Event until one is chosen.
    final eventId = context.watch<StaffEventProvider>().eventId;
    if (eventId == null) return const Scaffold();
    return ChangeNotifierProvider<RaffleDrawViewModel>(
      key: ValueKey(eventId),
      create: (_) => RaffleDrawViewModel(eventId: eventId),
      child: const _RaffleListView(),
    );
  }
}

class _RaffleListView extends StatefulWidget {
  const _RaffleListView();

  @override
  State<_RaffleListView> createState() => _RaffleListViewState();
}

class _RaffleListViewState extends State<_RaffleListView> {
  RaffleDrawTopTab _tab = RaffleDrawTopTab.raffles;

  Future<void> _openRaffle(
    BuildContext context,
    RaffleDrawViewModel vm,
    RaffleModel raffle,
  ) async {
    vm.selectRaffle(raffle);
    await Navigator.of(context).push(
      raffleDrawNormalPageRoute<void>(RaffleDrawDetailPage(viewModel: vm)),
    );
    if (context.mounted) vm.clearSelection();
  }

  void _selectTab(RaffleDrawTopTab tab, RaffleDrawViewModel vm) {
    if (_tab == tab) return;
    setState(() => _tab = tab);
    if (tab == RaffleDrawTopTab.winners) {
      vm.loadGlobalWinnersIfNeeded();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RaffleDrawViewModel>();

    return Scaffold(
      body: AppSafeArea(
        top: true,
        child: Column(
          children: [
            const _TopBar(),
            // Filters only the Raffles List (Winners is a global list)
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
              child: RaffleDrawRafflesSearchBar(
                onChanged: vm.updateRaffleSearchQuery,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
              child: RaffleDrawTopToggle(
                selected: _tab,
                onSelected: (t) => _selectTab(t, vm),
              ),
            ),
            Expanded(
              child: _tab == RaffleDrawTopTab.raffles
                  ? RaffleDrawRafflesListBody(
                      vm: vm,
                      onOpenRaffle: (r) => _openRaffle(context, vm, r),
                    )
                  : RaffleDrawWinnersListBody(vm: vm),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final borderColor = context.appColors.border;
    final iconColor = context.appColors.ink;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: borderColor),
              ),
              child: Icon(
                PhosphorIconsBold.arrowLeft,
                size: 18.r,
                color: iconColor,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              l10n.raffleDrawTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w900,
                color: iconColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
