class SessionModel {
  final String id;
  final String
  deviceType; // "Mobile", "mobile", "android", "Web", "Desktop", "Tablet"
  final String deviceName;
  final String ipAddress;
  final String lastActiveAt;
  final String createdAt;
  final bool isCurrent;

  const SessionModel({
    required this.id,
    required this.deviceType,
    required this.deviceName,
    required this.ipAddress,
    required this.lastActiveAt,
    required this.createdAt,
    required this.isCurrent,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: json['id'] ?? '',
      deviceType: json['deviceType'] ?? '',
      deviceName: json['deviceName'] ?? '',
      ipAddress: json['ipAddress'] ?? '',
      lastActiveAt: json['lastActiveAt'] ?? '',
      createdAt: json['createdAt'] ?? '',
      isCurrent: json['isCurrent'] ?? false,
    );
  }

  /// Normalised lowercase for type checks
  String get deviceTypeLower => deviceType.toLowerCase();

  bool get isMobile =>
      deviceTypeLower == 'mobile' || deviceTypeLower == 'android';

  bool get isTablet => deviceTypeLower == 'tablet';

  bool get isDesktop => deviceTypeLower == 'desktop';

  bool get isWeb => deviceTypeLower == 'web';
}
