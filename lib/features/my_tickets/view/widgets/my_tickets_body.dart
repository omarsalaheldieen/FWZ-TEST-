import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/features/my_tickets/view/widgets/my_ticket_card_shimmer.dart';
import 'package:fwz/features/my_tickets/view/widgets/my_ticket_card_widget.dart';
import 'package:fwz/features/my_tickets/view/widgets/my_tickets_empty_state.dart';
import 'package:fwz/features/my_tickets/view_model/my_tickets_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// The ticket list: one lazy ListView, so only visible cards are built.
class MyTicketsBody extends StatelessWidget {
  final MyTicketsViewModel vm;

  const MyTicketsBody({super.key, required this.vm});

  static final _physics = const ClampingScrollPhysics(
    parent: AlwaysScrollableScrollPhysics(),
  );

  EdgeInsets get _padding => EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (vm.isLoading) {
      return ListView.builder(
        physics: _physics,
        padding: _padding,
        itemCount: 3,
        itemBuilder: (_, i) => Padding(
          padding: EdgeInsets.only(bottom: 16.h),
          child: const MyTicketCardShimmer(),
        ),
      );
    }

    if (vm.error != null) {
      return ListView(
        physics: _physics,
        padding: _padding,
        // A one-child ListView keeps pull-to-refresh working on errors.
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 48.h),
            child: Center(
              child: Text(
                vm.error!,
                textAlign: TextAlign.center,
                style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodyMedium?.copyWith(
                  color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => theme.colorScheme.error),
                ))?.copyWith(color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => theme.colorScheme.error)),
              ),
            ),
          ),
        ],
      );
    }

    // Read once; the filtered list shouldn't be recomputed per item.
    final list = vm.currentList;

    if (list.isEmpty) {
      return ListView(
        physics: _physics,
        padding: _padding,
        children: [
          SizedBox(
            height: 360.h,
            child: MyTicketsEmptyState(
              tab: vm.selectedTab,
              hasSearchQuery: vm.searchQuery.isNotEmpty,
            ),
          ),
        ],
      );
    }

    // ValueKey per card so a rebuild never reuses another card's image.
    return ListView.separated(
      physics: _physics,
      padding: _padding,
      itemCount: list.length,
      separatorBuilder: (_, _) => SizedBox(height: 16.h),
      itemBuilder: (_, i) {
        final ticket = list[i];
        return MyTicketCardWidget(
          key: ValueKey(ticket.id),
          ticket: ticket,
          // Only used for switched tickets (Upgraded vs Switched badge).
          isUpgradeSwitch: ticket.isSwitched ? vm.isTierUpgrade(ticket) : true,
          onTransferred: () => vm.refresh(context),
        );
      },
    );
  }
}
