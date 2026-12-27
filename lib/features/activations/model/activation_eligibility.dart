import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/eligibility/ticket_tier_eligibility.dart';
import 'package:fwz/data/models/activation/activation_model.dart';

/// Ticket-tier lock for activation cards, scoped to today's used tickets:
/// no ticket or none used today never locks.
extension ActivationEligibility on ActivationModel {
  /// Whether the card is locked: `lockedTicketTypes` when the API sends it,
  /// else the `ticketTypes` allow-list. Pure (called from build()).
  bool isLockedFor(UserTicketsProvider userTickets) {
    if (lockedTicketTypes.isNotEmpty) {
      return TicketTierEligibility.isLockedByExclusion(
        lockedTicketTypeIds: lockedTicketTypes.map((t) => t.id),
        ownedTicketTypeIdsToday: userTickets.usedTicketTypeIdsToday,
        hasCheckedInToday: userTickets.hasAnyUsedTicketToday,
        requireCheckedInToday: true,
      );
    }
    return TicketTierEligibility.isLocked(
      requiredTicketTypeIds: ticketTypes.map((t) => t.id),
      ownedTicketTypeIdsToday: userTickets.usedTicketTypeIdsToday,
      hasCheckedInToday: userTickets.hasAnyUsedTicketToday,
      requireCheckedInToday: true,
    );
  }

  /// [ticketTypes] the locked box may name (Gold/Regular); all if none.
  List<ActivationTicketTypeRef> get lockedBoxTicketTypes {
    final visible = ticketTypes
        .where((t) => TicketTierEligibility.isVisibleInLockedBox(t.title))
        .toList();
    return visible.isEmpty ? ticketTypes : visible;
  }

  /// Same filtering for [lockedTicketTypes] — the exclusion-list fallback
  /// `_LockedTypesBox` shows when [ticketTypes] is empty.
  List<ActivationTicketTypeRef> get lockedBoxLockedTicketTypes {
    final visible = lockedTicketTypes
        .where((t) => TicketTierEligibility.isVisibleInLockedBox(t.title))
        .toList();
    return visible.isEmpty ? lockedTicketTypes : visible;
  }
}
