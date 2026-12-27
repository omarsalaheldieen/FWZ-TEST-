import 'package:dio/dio.dart';
import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/notification/device_token_request.dart';
import 'package:fwz/data/models/notification/notification_list_response.dart';
import 'package:fwz/data/models/notification/notification_model.dart';

class NotificationRepository {
  NotificationRepository._();
  static final NotificationRepository instance = NotificationRepository._();

  final Dio _dio = DioClient.dio;

  // Cached per account (CachePolicies.notifications: shown instantly,
  // always refreshed). Read / read-all invalidate it.
  static const _notifications = CachedResource<NotificationListResponse>(
    policy: CachePolicies.notifications,
    parse: NotificationListResponse.fromJson,
  );

  /// GET /me/notifications
  Future<NotificationListResponse> getNotifications({bool force = false}) =>
      _notifications.fetch(ApiEndpoints.notifications, force: force);

  /// The saved copy for the signed-in account, or null; never the network.
  Future<Cached<NotificationListResponse>?> peekNotifications() =>
      _notifications.peek(ApiEndpoints.notifications);

  /// GET /me/notifications/unread-count
  Future<int> getUnreadCount() async {
    final response = await _dio.get(ApiEndpoints.notificationsUnreadCount);
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>? ?? {};
    return data['count'] as int? ?? 0;
  }

  /// POST /me/notifications/read-all — returns how many were marked read.
  Future<int> markAllRead() async {
    final response = await _dio.post(ApiEndpoints.notificationsReadAll);
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>? ?? {};
    return data['marked'] as int? ?? 0;
  }

  /// POST /me/notifications/:id/read
  Future<NotificationModel> markRead(String id) async {
    final response = await _dio.post(ApiEndpoints.notificationReadById(id));
    final body = response.data as Map<String, dynamic>;
    return NotificationModel.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// POST /me/device-tokens
  Future<void> registerDeviceToken(DeviceTokenRequest request) async {
    await _dio.post(ApiEndpoints.deviceTokens, data: request.toJson());
  }
}
