import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/eligibility/ticket_tier_eligibility.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';

/// Client-side tier lock for raffles via [TicketTierEligibility]; nothing
/// locks before today's check-in.
extension RaffleEligibility on RaffleModel {
  /// Locked unless a [ticketTypes] id matches a ticket used today. Pure
  /// (called from build()), so never log here.
  bool isLockedFor(UserTicketsProvider userTickets) =>
      TicketTierEligibility.isLocked(
        requiredTicketTypeIds: ticketTypes.map((t) => t.id),
        ownedTicketTypeIdsToday: userTickets.usedTicketTypeIdsToday,
        hasCheckedInToday: userTickets.hasAnyUsedTicketToday,
        requireCheckedInToday: true,
      );

  /// Tiers named in the locked box: only Gold and Regular (the full list
  /// overflows), or every tier when neither is present. Display only.
  List<RaffleTicketTypeRef> get lockedBoxTicketTypes {
    final visible = ticketTypes
        .where((t) => TicketTierEligibility.isVisibleInLockedBox(t.title))
        .toList();
    return visible.isEmpty ? ticketTypes : visible;
  }
}
