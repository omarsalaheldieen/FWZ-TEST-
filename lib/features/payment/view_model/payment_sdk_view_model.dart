import 'package:flutter/foundation.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/analytics/meta_events_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/core/services/paymob/paymob_sdk_service.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/checkout/checkout_model.dart';
import 'package:fwz/data/repositories/checkout_repository.dart';
import 'package:fwz/features/payment/model/payment_result_args.dart';

/// Result of an SDK launch attempt.
sealed class PaymentLaunchOutcome {
  const PaymentLaunchOutcome();
}

/// Normal paid flow: go to PaymentResultPage.
class PaymentLaunchPaid extends PaymentLaunchOutcome {
  final PaymentResultArgs args;
  const PaymentLaunchPaid(this.args);
}

/// Free order (already fulfilled, no SDK). Safety net: CartOrderSummary
/// handles free orders before this VM exists.
class PaymentLaunchFree extends PaymentLaunchOutcome {
  final String orderId;
  final String currency;
  const PaymentLaunchFree({required this.orderId, required this.currency});
}

/// The VM is in its error state; the checkout page shows it.
class PaymentLaunchError extends PaymentLaunchOutcome {
  const PaymentLaunchError();
}

enum PaymentSdkState {
  idle,
  launching, // native SDK is open, waiting for user
  error,
}

/// Launches the Paymob SDK (checkout or retry-payment) and maps its result
/// to [PaymentResultArgs].
class PaymentSdkViewModel extends ChangeNotifier {
  PaymentSdkState _state = PaymentSdkState.idle;
  PaymentSdkState get state => _state;

  bool get isLaunching => _state == PaymentSdkState.launching;
  bool get isBusy => isLaunching;
  bool get hasError => _state == PaymentSdkState.error;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String _orderId = '';
  String get orderId => _orderId;

  String _orderMerchantRef = '';
  String get orderMerchantRef => _orderMerchantRef;

  /// Launches with the CheckoutResponse CartOrderSummary already fetched.
  Future<PaymentLaunchOutcome?> launchFromCart({
    required CheckoutResponse preFetched,
  }) async {
    if (isBusy) return null;
    return _launchSdk(preFetched);
  }

  /// Gets fresh credentials from retry-payment, then launches (never free).
  Future<PaymentResultArgs?> launchFromRetry(String orderId) async {
    if (isBusy) return null;

    _state = PaymentSdkState.launching;
    _errorMessage = null;
    notifyListeners();

    try {
      final checkout = await CheckoutRepository.instance.retryPayment(orderId);
      final outcome = await _launchSdk(checkout);
      if (outcome is PaymentLaunchPaid) return outcome.args;
      return null;
    } catch (e, st) {
      log.error('[PaymentSdkViewModel] retryPayment failed', e, st);
      _errorMessage = appL10n().paymentStartError;
      _state = PaymentSdkState.error;
      notifyListeners();
      return null;
    }
  }

  // Core SDK launch
  Future<PaymentLaunchOutcome> _launchSdk(CheckoutResponse checkout) async {
    _orderId = checkout.orderId;
    _orderMerchantRef = checkout.orderMerchantRef;

    // Safety net: free order reached this VM unexpectedly.
    if (checkout.isFreeOrder) {
      log.debug(
        '[PaymentSdkViewModel] unexpected free order — orderId=$_orderId',
      );
      _state = PaymentSdkState.idle;
      notifyListeners();
      CartProvider.instance.clear();
      AnalyticsService.logPaymentSuccess(
        amount: 0,
        currency: checkout.currency,
      );
      // No Meta purchase: a zero-value order would skew campaign
      // optimization toward non-paying conversions.
      return PaymentLaunchFree(orderId: _orderId, currency: checkout.currency);
    }

    final pk = checkout.paymentPublicKey;
    final csk = checkout.paymentClientSecret;

    if (pk == null || pk.isEmpty || csk == null || csk.isEmpty) {
      log.error('[PaymentSdkViewModel] missing SDK credentials — pk=$pk');
      _errorMessage = appL10n().paymentStartError;
      _state = PaymentSdkState.error;
      notifyListeners();
      return const PaymentLaunchError();
    }

    AnalyticsService.logPaymentStarted(amount: 0, currency: checkout.currency);
    // Meta add_payment_info: a funnel step as the SDK opens, not a purchase.
    MetaEventsService.logAddedPaymentInfo(currency: checkout.currency);

    _state = PaymentSdkState.launching;
    notifyListeners();

    log.debug(
      '[PaymentSdkViewModel] launching SDK — orderId=$_orderId merchantRef=$_orderMerchantRef',
    );

    try {
      final PaymobTransactionResult result = await PaymobSdkService.pay(
        publicKey: pk,
        clientSecret: csk,
        appName: 'FWZ',
        showSaveCard: false,
        saveCardDefault: false,
      );

      log.debug('[PaymentSdkViewModel] SDK result: $result');

      _state = PaymentSdkState.idle;
      notifyListeners();

      final args = switch (result) {
        PaymobTransactionResult.success => PaymentResultArgs(
          orderMerchantRef: _orderMerchantRef,
          deepLinkIsSuccess: true,
          shouldVerify: true,
          orderId: _orderId,
        ),
        PaymobTransactionResult.pending => PaymentResultArgs(
          orderMerchantRef: _orderMerchantRef,
          deepLinkIsSuccess: true,
          shouldVerify: true,
          orderId: _orderId,
        ),
        PaymobTransactionResult.failure => PaymentResultArgs(
          orderMerchantRef: _orderMerchantRef,
          deepLinkIsSuccess: false,
          shouldVerify: true,
          orderId: _orderId,
        ),
        PaymobTransactionResult.unknown => PaymentResultArgs(
          orderMerchantRef: _orderMerchantRef,
          deepLinkIsSuccess: false,
          shouldVerify: false,
          orderId: _orderId,
        ),
      };
      return PaymentLaunchPaid(args);
    } on PaymobSdkException catch (e) {
      log.error('[PaymentSdkViewModel] PaymobSdkException: ${e.message}');
      _errorMessage = e.message;
      _state = PaymentSdkState.error;
      notifyListeners();
      return const PaymentLaunchError();
    } catch (e, st) {
      log.error('[PaymentSdkViewModel] SDK unexpected error', e, st);
      _errorMessage = appL10n().paymentNotCompletedError;
      _state = PaymentSdkState.error;
      notifyListeners();
      return const PaymentLaunchError();
    }
  }
}
