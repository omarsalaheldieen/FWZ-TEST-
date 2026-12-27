/// Notification icon type; unknown values map to [NotificationIcon.system].
enum NotificationIcon {
  account,
  system,
  ticket,
  payment,
  event;

  static NotificationIcon fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'ACCOUNT':
        return NotificationIcon.account;
      case 'TICKET':
        return NotificationIcon.ticket;
      case 'PAYMENT':
        return NotificationIcon.payment;
      case 'EVENT':
        return NotificationIcon.event;
      default:
        return NotificationIcon.system;
    }
  }
}

/// Color accent returned by the API.
/// Values: INFO, SUCCESS, WARNING, DANGER, DEFAULT
enum NotificationColor {
  info,
  success,
  warning,
  danger,
  defaultColor;

  static NotificationColor fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'INFO':
        return NotificationColor.info;
      case 'SUCCESS':
        return NotificationColor.success;
      case 'WARNING':
        return NotificationColor.warning;
      case 'DANGER':
        return NotificationColor.danger;
      default:
        return NotificationColor.defaultColor;
    }
  }
}

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    required this.category,
    this.targetType,
    this.targetId,
    this.readAt,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String title;
  final String body;
  final NotificationIcon icon;
  final NotificationColor color;
  final String category;
  final String? targetType;
  final String? targetId;
  final String? readAt;
  final String createdAt;

  /// True when readAt is set — single source of truth for read state.
  bool get isRead => readAt != null;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      icon: NotificationIcon.fromString(json['icon'] as String?),
      color: NotificationColor.fromString(json['color'] as String?),
      category: json['category'] as String? ?? '',
      targetType: json['targetType'] as String?,
      targetId: json['targetId'] as String?,
      readAt: json['readAt'] as String?,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  /// Returns a copy of this notification with readAt set to now.
  NotificationModel copyAsRead() {
    return NotificationModel(
      id: id,
      type: type,
      title: title,
      body: body,
      icon: icon,
      color: color,
      category: category,
      targetType: targetType,
      targetId: targetId,
      readAt: DateTime.now().toIso8601String(),
      createdAt: createdAt,
    );
  }
}
