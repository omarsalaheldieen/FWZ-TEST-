import 'package:dio/dio.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/cart/cart_api_model.dart';

class CartRepository {
  CartRepository._();
  static final CartRepository instance = CartRepository._();

  final Dio _dio = DioClient.dio;

  /// GET /cart — fetch full cart
  Future<CartApiModel> getCart() async {
    final response = await _dio.get('/cart');
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return CartApiModel.fromJson(data);
  }

  /// POST /cart/items — add item to cart
  /// Returns updated cart.
  Future<CartApiModel> addItem(AddToCartRequest request) async {
    final response = await _dio.post('/cart/items', data: request.toJson());
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return CartApiModel.fromJson(data);
  }

  /// DELETE /cart/items/:itemId — remove one cart item
  Future<void> removeItem(String cartItemId) async {
    await _dio.delete('/cart/items/$cartItemId');
  }

  /// POST /cart/codes — applies a redemption code; returns its status
  /// (e.g. APPLIED, TICKET_NOT_IN_CART) and the updated cart.
  Future<ApplyRedemptionCodeResponse> applyRedemptionCode(String code) async {
    final response = await _dio.post('/cart/codes', data: {'code': code});
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return ApplyRedemptionCodeResponse.fromJson(data);
  }

  /// POST /cart/codes/confirm — confirms a CONFIRM_* redemption and applies
  /// it; returns the updated cart directly (no `status` wrapper).
  Future<CartApiModel> confirmRedemptionCode(String code) async {
    final response = await _dio.post(
      '/cart/codes/confirm',
      data: {'code': code},
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return CartApiModel.fromJson(data);
  }

  /// DELETE /cart/codes/:code — remove an applied redemption code.
  /// Returns the updated full cart.
  Future<CartApiModel> removeRedemptionCode(String code) async {
    final response = await _dio.delete('/cart/codes/$code');
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return CartApiModel.fromJson(data);
  }
}
