/// Args from PaymentSdkViewModel to PaymentResultPage (kept in model/ to
/// avoid circular view imports).
class PaymentResultArgs {
  /// CheckoutResponse.orderMerchantRef, sent to verify-payment.
  final String orderMerchantRef;

  /// SDK returned 'Successfull' or 'Pending'; when false the fail UI shows
  /// regardless of the verify result.
  final bool deepLinkIsSuccess;

  /// Call verify-payment: every outcome except 'unknown' ('Rejected' tells
  /// the backend about the failure).
  final bool shouldVerify;

  /// CheckoutResponse.orderId, for retry-payment in PaymentFailContent.
  final String orderId;

  const PaymentResultArgs({
    this.orderMerchantRef = '',
    this.deepLinkIsSuccess = true,
    this.shouldVerify = true,
    this.orderId = '',
  });
}
