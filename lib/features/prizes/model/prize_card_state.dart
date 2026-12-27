/// Mutually exclusive prize card states; precedence lives in
/// [prizeCardStateFor].
enum PrizeCardState {
  /// In the draft basket but no longer redeemable (stock or cap): red border,
  /// the reason, and a stepper that only goes down. Checked first, so a
  /// sold-out prize can still be taken out of the basket.
  invalid,

  /// Nobody can claim it: dimmed + red "Sold Out" pill. Before the tier
  /// states, since no upgrade can fix it.
  soldOut,

  /// The per-user allowance is used up (orange "N/M Redeemed" pill); shown
  /// even before check-in.
  redeemed,

  /// No USED ticket today: normal look, but no lock and no Add control (same
  /// rule as ActivationEligibility.isLockedFor).
  browseOnly,

  /// Tier not eligible: dimmed + lock "TIER" pill + "Upgrade to unlock".
  /// Only reachable after check-in.
  locked,

  /// In the draft basket — shows the − n + stepper.
  selected,

  /// Claimable, not yet selected — shows the lime "+" button.
  available,
}

/// Resolves a card's state; the order is precedence. [quantity] is the
/// draft selection, not the already-redeemed myQuantity.
PrizeCardState prizeCardStateFor({
  required bool isInvalid,
  required bool isSoldOut,
  required bool isEligible,
  required bool isMaxedOut,
  required bool hasCheckedInToday,
  required int quantity,
}) {
  if (isInvalid) return PrizeCardState.invalid;
  if (isSoldOut) return PrizeCardState.soldOut;
  if (isMaxedOut) return PrizeCardState.redeemed;
  if (!hasCheckedInToday) return PrizeCardState.browseOnly;
  if (!isEligible) return PrizeCardState.locked;
  if (quantity > 0) return PrizeCardState.selected;
  return PrizeCardState.available;
}

/// Dimmed and unactionable; browseOnly looks like a normal card.
bool isDimmedState(PrizeCardState state) =>
    state == PrizeCardState.soldOut || state == PrizeCardState.locked;

/// All but sold-out and invalid cards open the detail sheet (locked shows
/// the upgrade CTA there; browse-only just shows the description).
bool opensDetailSheet(PrizeCardState state) =>
    state != PrizeCardState.soldOut && state != PrizeCardState.invalid;
