import 'dart:async';

import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/analytics/meta_events_service.dart';
import 'package:fwz/core/services/app_review/app_review_service.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/checkout/checkout_model.dart';
import 'package:fwz/data/repositories/checkout_repository.dart';
import 'package:fwz/features/payment/model/payment_model.dart';
import 'package:material_ui/material_ui.dart';

enum PaymentVerifyState {
  loading,
  success,
  fail,
  error,

  /// The card was charged but the order didn't confirm (not a [fail]).
  paidButOrderNotConfirmed,
}

// Max verify polls on the success path before the error state.
const int _kMaxRetries = 5;

// Delay between polls (none before the first).
const Duration _kRetryDelay = Duration(seconds: 2);

/// Drives PaymentResultPage: success polls verify-payment through webhook
/// lag; rejected verifies once and fails; unknown fails.
class PaymentViewModel extends ChangeNotifier {
  PaymentViewModel({
    required this.orderMerchantRef,
    required this.deepLinkIsSuccess,
    required this.shouldVerify,
    required this.orderId,
  }) {
    if (shouldVerify) {
      // Success or rejected path; deepLinkIsSuccess decides whether the
      // success UI is possible.
      WidgetsBinding.instance.addPostFrameCallback((_) => _verify());
    } else {
      // Unknown result: no verify, straight to fail
      _state = PaymentVerifyState.fail;
      AnalyticsService.logPaymentFailed(amount: 0, currency: 'EGP');
      MetaEventsService.logPaymentFailed(currency: 'EGP');
      // No notifyListeners(): build hasn't run yet.
    }
  }

  final String orderMerchantRef;
  final bool deepLinkIsSuccess;

  /// False only for an unknown SDK result (direct fail, no network call).
  final bool shouldVerify;

  /// For retry-payment in PaymentFailContent.
  final String orderId;

  PaymentVerifyState _state = PaymentVerifyState.loading;
  PaymentVerifyState get state => _state;

  bool get isLoading => _state == PaymentVerifyState.loading;
  bool get isSuccess => _state == PaymentVerifyState.success;
  bool get isFail => _state == PaymentVerifyState.fail;
  bool get hasError => _state == PaymentVerifyState.error;
  bool get isPaidButOrderNotConfirmed =>
      _state == PaymentVerifyState.paidButOrderNotConfirmed;

  PaymentReceiptModel? _receipt;
  PaymentReceiptModel? get receipt => _receipt;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// POST /orders/me/verify-payment. Success path polls up to _kMaxRetries;
  /// rejected path calls once (best effort) and always ends in fail.
  Future<void> _verify() async {
    if (!_mounted) return;

    _state = PaymentVerifyState.loading;
    _errorMessage = null;
    notifyListeners();

    // Rejected path: one best-effort verify, always fail
    if (!deepLinkIsSuccess) {
      try {
        final res = await CheckoutRepository.instance.verifyPayment(
          orderMerchantRef,
        );
        if (_mounted) {
          _receipt = PaymentReceiptModel.fromVerify(res);
        }
      } catch (e, st) {
        // Best effort: the SDK already confirmed the rejection
        AppLogger().error(
          '[PaymentViewModel] verifyPayment (rejected path) failed',
          e,
          st,
        );
      }

      if (!_mounted) return;
      _state = PaymentVerifyState.fail;
      AnalyticsService.logPaymentFailed(amount: 0, currency: 'EGP');
      MetaEventsService.logPaymentFailed(currency: 'EGP');
      notifyListeners();
      return;
    }

    // Success path: poll up to _kMaxRetries
    try {
      VerifyPaymentResponse? lastRes;

      for (int attempt = 1; attempt <= _kMaxRetries; attempt++) {
        // Wait before every attempt except the first.
        if (attempt > 1) {
          await Future.delayed(_kRetryDelay);
        }

        if (!_mounted) return;

        final res = await CheckoutRepository.instance.verifyPayment(
          orderMerchantRef,
        );

        lastRes = res;

        // Success: stop polling
        if (res.isSuccess) break;

        // Any other final status: stop polling
        if (res.status != 'AWAITING_PAYMENT') break;

        // AWAITING_PAYMENT: the webhook hasn't landed yet; keep polling.
      }

      if (!_mounted) return;

      final res = lastRes!;
      _receipt = PaymentReceiptModel.fromVerify(res);

      if (res.isSuccess) {
        _state = PaymentVerifyState.success;
        CartProvider.instance.clear();
        // New tickets: drop the saved copies, then reload the shared list
        unawaited(_afterPurchase());
        AnalyticsService.logPaymentSuccess(
          amount: res.totalValue,
          currency: res.currency,
        );
        // Meta purchase fires only here, after verify confirms success;
        // orderId allows Conversions API dedup later.
        MetaEventsService.logPurchase(
          amount: res.totalValue,
          currency: res.currency,
          orderId: orderId,
        );
        // Fire-and-forget after a short delay so the review prompt doesn't
        // fight the success animation; never blocks the success UI.
        unawaited(
          Future.delayed(
            const Duration(milliseconds: 800),
            AppReviewService.maybeRequestReview,
          ),
        );
      } else if (res.status == 'AWAITING_PAYMENT') {
        // Polls exhausted, webhook still pending: error state with a manual
        // retry instead of a false fail.
        _errorMessage = appL10n().paymentStillProcessing;
        _state = PaymentVerifyState.error;
      } else if (res.isPaidButOrderNotConfirmed) {
        // Charged but the order landed CANCELLED: not a fail and no fail
        // events (telling the user to retry risks a double charge).
        _state = PaymentVerifyState.paidButOrderNotConfirmed;
        AnalyticsService.logPaymentPaidButOrderNotConfirmed(
          amount: res.totalValue,
          currency: res.currency,
        );
      } else {
        // Backend confirmed failure (PAYMENT_FAILED, CANCELLED, etc.)
        _state = PaymentVerifyState.fail;
        AnalyticsService.logPaymentFailed(
          amount: res.totalValue,
          currency: res.currency,
        );
        MetaEventsService.logPaymentFailed(currency: res.currency);
      }
    } catch (e, st) {
      if (!_mounted) return;
      AppLogger().error('[PaymentViewModel] verifyPayment failed', e, st);
      _errorMessage = appL10n().paymentVerifyRetryError;
      _state = PaymentVerifyState.error;
    }

    if (_mounted) notifyListeners();
  }

  /// Retry from the error state (network error or AWAITING_PAYMENT timeout);
  /// only the success path gets there.
  Future<void> retryVerify() => _verify();

  /// A purchase changes my tickets, my orders and the catalog's stock: drop
  /// their saved copies, then reload the shared tickets list.
  static Future<void> _afterPurchase() async {
    final cache = ApiCache.instance;
    await Future.wait([
      cache.invalidatePath(ApiEndpoints.userTicketsMe),
      cache.invalidatePath(ApiEndpoints.myOrders),
      cache.invalidatePath(ApiEndpoints.tickets),
    ]);
    await UserTicketsProvider.instance.reload();
  }

  // Lifecycle guard
  bool _mounted = true;

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }
}
