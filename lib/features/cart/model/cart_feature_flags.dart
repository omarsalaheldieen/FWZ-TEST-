/// Compile-time cart feature flags (swap for remote values later).
class CartFeatureFlags {
  CartFeatureFlags._();

  /// true: each cart item shows a single "Remove" pill instead of the
  /// quantity stepper (one ticket per day); false: the +/- stepper.
  static const bool singleUnitCartItemsEnabled = true;
}
