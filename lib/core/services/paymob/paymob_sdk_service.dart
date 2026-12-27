import 'package:flutter_paymob_sdk/flutter_paymob_sdk.dart';
import 'package:material_ui/material_ui.dart';

enum PaymobTransactionResult {
  /// Payment accepted — gateway confirmed success.
  success,

  /// Payment declined — gateway rejected the transaction.
  failure,

  /// Payment pending — gateway has not yet confirmed (async flow).
  /// Treat as success path and call verify-payment to get the real status.
  pending,

  /// Unexpected/unmapped response from the SDK — treat as error.
  unknown,
}

class PaymobSdkException implements Exception {
  final String message;
  const PaymobSdkException(this.message);

  @override
  String toString() => 'PaymobSdkException: $message';
}

/// Paymob native SDK bridge.
class PaymobSdkService {
  PaymobSdkService._();

  static final PaymobService _service = PaymobService();

  /// Opens the native Paymob checkout and waits for the result.
  /// Throws [PaymobSdkException] when the SDK fails.
  static Future<PaymobTransactionResult> pay({
    required String publicKey,
    required String clientSecret,
    Color? buttonBackgroundColor,
    Color? buttonTextColor,
    bool showSaveCard = false,
    bool saveCardDefault = false,
    String? appName,
  }) async {
    try {
      final result = await _service.payWithPaymob(
        publicKey: publicKey,
        clientSecret: clientSecret,
        customization: PaymobCustomization(
          appName: appName ?? 'FWZ',
          buttonBackgroundColor: buttonBackgroundColor,
          buttonTextColor: buttonTextColor,
          showSaveCard: showSaveCard,
          saveCardDefault: saveCardDefault,
        ),
      );

      if (result.isSuccessful) return PaymobTransactionResult.success;
      if (result.isPending) return PaymobTransactionResult.pending;
      if (result.isFailure) return PaymobTransactionResult.failure;

      return PaymobTransactionResult.unknown;
    } catch (e) {
      throw PaymobSdkException(e.toString());
    }
  }
}
