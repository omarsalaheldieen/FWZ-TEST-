import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class PaymentAnalytics {
  PaymentAnalytics._();

  static const String _paymentStarted = 'payment_started';
  static const String _paymentSuccess = 'payment_success';
  static const String _paymentFailed = 'payment_failed';
  static const String _paymentPaidButOrderNotConfirmed =
      'payment_paid_order_not_confirmed';

  /// Payment session started.
  static Future<void> logPaymentStarted({
    required double amount,
    required String currency,
  }) => AnalyticsDispatcher.capture(_paymentStarted, <String, Object>{
    'amount': amount,
    'currency': currency,
  });

  /// Payment succeeded.
  static Future<void> logPaymentSuccess({
    required double amount,
    required String currency,
  }) async {
    try {
      await AnalyticsDispatcher.analytics.logPurchase(
        currency: currency,
        value: amount,
      );
    } catch (_) {}
    await AnalyticsDispatcher.capture(_paymentSuccess, <String, Object>{
      'amount': amount,
      'currency': currency,
    });
  }

  /// Payment failed.
  static Future<void> logPaymentFailed({
    required double amount,
    required String currency,
  }) => AnalyticsDispatcher.capture(_paymentFailed, <String, Object>{
    'amount': amount,
    'currency': currency,
  });

  /// Paid, but the order isn't confirmed (a backend race; not a failure).
  static Future<void> logPaymentPaidButOrderNotConfirmed({
    required double amount,
    required String currency,
  }) => AnalyticsDispatcher.capture(
    _paymentPaidButOrderNotConfirmed,
    <String, Object>{'amount': amount, 'currency': currency},
  );
}
