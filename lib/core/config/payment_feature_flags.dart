/// Compile-time payment switches shared by every checkout surface (same
/// pattern as the per-feature flags; swap for remote values later).
abstract final class PaymentFeatureFlags {
  /// "Pay with valU" (CARD_ONLY) everywhere it appears. false hides the
  /// button and the app never sends CARD_ONLY.
  static const bool valuEnabled = false;
}
