import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/eligibility/ticket_tier_eligibility.dart';
import 'package:fwz/data/models/prize/prize_model.dart';

/// Client-side tier lock via [TicketTierEligibility], as a view-layer
/// extension so the data model never imports a provider.
extension PrizeEligibility on PrizeModel {
  /// Locked unless a [ticketTypes] id matches a ticket type used today;
  /// untiered prizes never lock.
  bool isTierLockedFor(UserTicketsProvider userTickets) =>
      TicketTierEligibility.isLocked(
        requiredTicketTypeIds: ticketTypes.map((t) => t.id),
        ownedTicketTypeIdsToday: userTickets.usedTicketTypeIdsToday,
        hasCheckedInToday: userTickets.hasAnyUsedTicketToday,
        requireCheckedInToday: false,
      );
}
