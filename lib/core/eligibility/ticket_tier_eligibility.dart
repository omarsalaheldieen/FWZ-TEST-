/// Ticket-tier "locked" rules shared by Activations, Prizes and Raffles.
/// Pure (called from build()); no logging or provider reads here.
class TicketTierEligibility {
  const TicketTierEligibility._();

  /// Locked when the item requires tiers and the user used none of them
  /// today. [requireCheckedInToday]: never lock before today's check-in.
  static bool isLocked({
    required Iterable<String> requiredTicketTypeIds,
    required Set<String> ownedTicketTypeIdsToday,
    required bool hasCheckedInToday,
    required bool requireCheckedInToday,
  }) {
    if (requireCheckedInToday && !hasCheckedInToday) return false;
    if (requiredTicketTypeIds.isEmpty) return false;
    return !requiredTicketTypeIds.any(ownedTicketTypeIdsToday.contains);
  }

  /// Exclusion-list variant of [isLocked]: locked unless the user owns a
  /// tier that isn't in [lockedTicketTypeIds] (empty list: never locked).
  static bool isLockedByExclusion({
    required Iterable<String> lockedTicketTypeIds,
    required Set<String> ownedTicketTypeIdsToday,
    required bool hasCheckedInToday,
    required bool requireCheckedInToday,
  }) {
    if (requireCheckedInToday && !hasCheckedInToday) return false;
    final locked = lockedTicketTypeIds.toSet();
    if (locked.isEmpty) return false;
    return !ownedTicketTypeIdsToday.any((id) => !locked.contains(id));
  }

  /// Tier titles a locked overlay may show (case-insensitive).
  static const _visibleInLockedBoxTitles = {'gold', 'regular'};

  static bool isVisibleInLockedBox(String tierTitle) =>
      _visibleInLockedBoxTitles.contains(tierTitle.trim().toLowerCase());
}
