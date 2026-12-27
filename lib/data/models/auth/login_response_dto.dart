class LoginResponseDto {
  final bool success;
  final String message;
  final LoginData data;

  LoginResponseDto({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    return LoginResponseDto(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: LoginData.fromJson(json['data'] as Map<String, dynamic>),
    );
  }
}

class LoginData {
  final bool twoFactorRequired;
  final bool accountRestored;
  final LoginUserDto user; // partial user — auth fields only
  final String accessToken;
  final String refreshToken;

  LoginData({
    required this.twoFactorRequired,
    required this.accountRestored,
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      twoFactorRequired: json['twoFactorRequired'] as bool? ?? false,
      accountRestored: json['accountRestored'] as bool? ?? false,
      user: LoginUserDto.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
    );
  }
}

/// Partial user from the login endpoint (auth fields only); the full
/// profile comes from GET /me.
class LoginUserDto {
  final String id;
  final String username;
  final String email;
  final String? phone;
  final String displayName;
  final String? avatar;
  final String? qrCode;
  final bool isTwoFactorOn;
  final String otpChannel;
  final String status;
  final String language;
  final String? emailVerifiedAt;
  final String? phoneVerifiedAt;

  LoginUserDto({
    required this.id,
    required this.username,
    required this.email,
    this.phone,
    required this.displayName,
    this.avatar,
    this.qrCode,
    required this.isTwoFactorOn,
    required this.otpChannel,
    required this.status,
    required this.language,
    this.emailVerifiedAt,
    this.phoneVerifiedAt,
  });

  factory LoginUserDto.fromJson(Map<String, dynamic> json) {
    return LoginUserDto(
      id: json['id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      displayName:
          json['displayName'] as String? ?? json['username'] as String? ?? '',
      avatar: json['avatar'] as String?,
      qrCode: json['qrCode'] as String?,
      isTwoFactorOn: json['isTwoFactorOn'] as bool? ?? false,
      otpChannel: json['otpChannel'] as String? ?? 'EMAIL',
      status: json['status'] as String? ?? 'ACTIVE',
      language: json['language'] as String? ?? 'en',
      emailVerifiedAt: json['emailVerifiedAt'] as String?,
      phoneVerifiedAt: json['phoneVerifiedAt'] as String?,
    );
  }
}
