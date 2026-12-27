class DeviceTokenRequest {
  const DeviceTokenRequest({
    required this.deviceId,
    required this.token,
    required this.platform,
    required this.deviceName,
  });

  final String deviceId;
  final String token;

  /// Either "ANDROID" or "IOS" — must match backend enum exactly.
  final String platform;
  final String deviceName;

  Map<String, dynamic> toJson() => {
    'deviceId': deviceId,
    'token': token,
    'platform': platform,
    'deviceName': deviceName,
  };
}
