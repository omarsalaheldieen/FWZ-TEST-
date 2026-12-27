/// Compile-time switches for the tickets browse page (same pattern as the
/// home and my_tickets feature flags).
class TicketsFeatureFlags {
  TicketsFeatureFlags._();

  /// true: Add to Cart adds one unit and becomes an "Added" toggle. false:
  /// a +/- stepper. Only affects TicketCardWidget.
  static const bool oneTicketPerDayEnabled = true;

  /// With [oneTicketPerDayEnabled], locks other cards for a day already in
  /// the cart and offers Swap. false: cards are independent.
  static const bool lockOtherTiersOnSameDayEnabled = true;

  /// Compares cards with the user's held tickets (Owned, Upgrade,
  /// Included); beats the cart same-day lock. Fails open on error.
  static const bool ownershipStatesEnabled = true;
}
