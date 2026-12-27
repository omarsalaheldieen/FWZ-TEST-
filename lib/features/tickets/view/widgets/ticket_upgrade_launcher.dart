import 'package:fwz/features/my_tickets/view/widgets/switch_ticket_sheet.dart';
import 'package:fwz/features/tickets/model/ticket_model.dart';
import 'package:fwz/features/tickets/view_model/tickets_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// Browse-side Upgrade: quotes with the button spinner, then opens
/// SwitchTicketSheet. Returns true when the switch completed.
Future<bool> showTicketUpgradeFlow(
  BuildContext context, {
  required TicketCard card,
  required TicketsViewModel vm,
  required String currency,
}) async {
  if (vm.isUpgradeQuoting(card.id)) return false;

  // Quote (the button shows a spinner meanwhile)
  final prepared = await vm.prepareUpgradeForCard(context, card);

  if (!context.mounted) return false;

  if (prepared == null) {
    final message = vm.upgradeQuoteError;
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
    return false;
  }

  // Sheet, opened on confirm with the quote
  final source = prepared.source;
  final didSwitch = await SwitchTicketSheet.show(
    context,
    sourceUserTicketId: source.userTicketId,
    sourceTicketId: source.ticketId,
    eventId: source.eventId,
    eventDayId: source.eventDayId,
    sourceTitle: source.title,
    sourceTierName: source.tierName,
    sourceTierColorHex: source.tierColorHex,
    sourceDateLabel: source.dateLabel,
    sourcePrice: source.price,
    currency: currency,
    initialQuote: prepared.quote,
    initialTargetCandidate: prepared.target,
  );

  if (didSwitch) await vm.refreshOwnedTickets();
  return didSwitch;
}
