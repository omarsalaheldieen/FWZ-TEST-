class LoginRequest {
  final String identifier;
  final String password;
  final String deviceType;
  final String deviceName;

  LoginRequest({
    required this.identifier,
    required this.password,
    required this.deviceType,
    required this.deviceName,
  });

  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier,
      'password': password,
      'deviceType': deviceType,
      'deviceName': deviceName,
    };
  }
}
