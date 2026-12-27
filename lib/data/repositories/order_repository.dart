import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/order/order_model.dart';

class OrderRepository {
  OrderRepository._();
  static final OrderRepository instance = OrderRepository._();

  // Cached per account (CachePolicies.myOrders: shown instantly, always
  // refreshed). Purchases invalidate it. fromJson reads the whole envelope
  // (`data` and `meta`).
  static const _myOrders = CachedResource<OrderListResponse>(
    policy: CachePolicies.myOrders,
    parse: OrderListResponse.fromJson,
  );

  /// GET /orders/me — the user's orders (paginated; the first page).
  Future<OrderListResponse> getMyOrders({bool force = false}) =>
      _myOrders.fetch(ApiEndpoints.myOrders, force: force);

  /// The saved copy for the signed-in account, or null; never the network.
  Future<Cached<OrderListResponse>?> peekMyOrders() =>
      _myOrders.peek(ApiEndpoints.myOrders);

  /// GET /orders/me/:id — one order's detail.
  Future<OrderDetailModel> getOrderById(String id) async {
    final response = await DioClient.dio.get<Map<String, dynamic>>(
      ApiEndpoints.orderById(id),
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return OrderDetailModel.fromJson(data);
  }
}
