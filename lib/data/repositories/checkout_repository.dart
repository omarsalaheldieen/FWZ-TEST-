import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/checkout/checkout_model.dart';

class CheckoutRepository {
  CheckoutRepository._();
  static final CheckoutRepository instance = CheckoutRepository._();

  /// POST /checkout — the backend creates the Paymob intention; [paymentMode]
  /// is 'STANDARD' or 'CARD_ONLY' (Valu prepaid card).
  Future<CheckoutResponse> initiateCheckout({
    String clientType = 'MOBILE',
    String paymentMode = 'STANDARD',
  }) async {
    final response = await DioClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.checkout,
      data: {'clientType': clientType, 'paymentMode': paymentMode},
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return CheckoutResponse.fromJson(data);
  }

  /// POST /orders/me/verify-payment with CheckoutResponse.orderMerchantRef.
  Future<VerifyPaymentResponse> verifyPayment(String orderMerchantRef) async {
    final response = await DioClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.verifyPayment,
      data: {'orderMerchantRef': orderMerchantRef},
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return VerifyPaymentResponse.fromJson(data);
  }

  /// POST /orders/me/:id/retry-payment — returns a NEW orderMerchantRef;
  /// callers must replace the stored one.
  Future<CheckoutResponse> retryPayment(String orderId) async {
    final response = await DioClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.retryPayment(orderId),
      data: {'clientType': 'MOBILE'},
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return CheckoutResponse.fromJson(data);
  }
}
