import 'package:fwz/data/models/common/page_meta.dart';
import 'package:fwz/data/models/notification/notification_model.dart';

class NotificationListResponse {
  const NotificationListResponse({
    required this.notifications,
    required this.meta,
  });

  final List<NotificationModel> notifications;
  final PageMeta meta;

  /// Parses the full API envelope:
  /// { "success": true, "data": [...], "meta": {...} }
  factory NotificationListResponse.fromJson(Map<String, dynamic> json) {
    final dataList = json['data'] as List<dynamic>? ?? [];
    final metaJson = json['meta'] as Map<String, dynamic>? ?? {};

    return NotificationListResponse(
      notifications: dataList
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta: PageMeta.fromJson(metaJson, defaultLimit: 100),
    );
  }
}
