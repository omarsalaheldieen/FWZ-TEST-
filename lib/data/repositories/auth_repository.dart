import 'package:dio/dio.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/storage/user_storage.dart';
import 'package:fwz/data/models/auth/complete_register_request.dart';
import 'package:fwz/data/models/auth/create_new_password_reset.dart';
import 'package:fwz/data/models/auth/login_request.dart';
import 'package:fwz/data/models/auth/login_response_dto.dart';
import 'package:fwz/data/models/auth/register_validate_request.dart';
import 'package:fwz/data/models/auth/reset_password_request.dart';
import 'package:fwz/data/models/auth/send_otp_request.dart';
import 'package:fwz/data/models/auth/verify_otp_request.dart';
import 'package:fwz/data/models/auth/verify_response_dto.dart';
import 'package:fwz/data/models/user/user_model.dart';

/// Result of a successful login — carries the user and any special flags.
class LoginResult {
  final UserModel user;
  final bool accountRestored;

  const LoginResult({required this.user, required this.accountRestored});
}

class AuthRepository {
  static final instance = AuthRepository._();
  AuthRepository._();

  final Dio _dio = DioClient.dio;

  // Register validate
  Future<void> registerValidate(RegisterValidateRequest request) async {
    await _dio.post(
      ApiEndpoints.registerValidate,
      data: request.toJson(),
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
  }

  // Send OTP
  Future<void> sendOtp(SendOtpRequest request) async {
    final response = await _dio.post(
      ApiEndpoints.sendOtp,
      data: request.toJson(),
    );

    final otpResponse = SendOtpResponse.fromJson(response.data);
    await SecureStorageService.saveTransactionalToken(
      otpResponse.data.transactionalToken,
    );
    await SecureStorageService.saveOtpExpiryTime(
      DateTime.now()
          .add(Duration(seconds: otpResponse.data.expiresIn))
          .toIso8601String(),
    );
  }

  // Verify OTP
  Future<void> verifyOtp(VerifyOtpRequest request) async {
    final token = await SecureStorageService.getTransactionalToken();
    final response = await _dio.post(
      ApiEndpoints.verifyOtp,
      data: {'transactionalToken': token, 'code': request.code},
    );
    final dto = VerifyResponseDto.fromJson(response.data);
    await SecureStorageService.saveTransactionalToken(
      dto.data.transactionalToken,
    );
  }

  // Complete register
  Future<UserModel> completeRegister(CompleteRegisterRequest request) async {
    final token = await SecureStorageService.getTransactionalToken();

    final response = await _dio.post(
      ApiEndpoints.completeRegister,
      data: {
        'transactionalToken': token,
        'password': request.password,
        'deviceType': request.deviceType,
        'deviceName': request.deviceName,
      },
    );

    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;

    await SecureStorageService.saveTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
    final userData = data['user'] as Map<String, dynamic>;
    await SecureStorageService.saveUserId(userData['id'] as String);
    await SecureStorageService.deleteTransactionalToken();

    // Fetch the full profile from GET /me
    final profileResponse = await _dio.get(ApiEndpoints.me);
    final profileBody = profileResponse.data as Map<String, dynamic>;
    final fullUser = UserModel.fromJson(
      profileBody['data'] as Map<String, dynamic>,
    );
    await UserStorage.saveUser(fullUser);
    return fullUser;
  }

  // Login
  Future<LoginResult> login(LoginRequest request) async {
    final loginResponse = await _dio.post(
      ApiEndpoints.login,
      data: request.toJson(),
    );

    final dto = LoginResponseDto.fromJson(
      loginResponse.data as Map<String, dynamic>,
    );

    // 1. Save tokens immediately so the next call has auth
    await SecureStorageService.saveTokens(
      accessToken: dto.data.accessToken,
      refreshToken: dto.data.refreshToken,
    );
    await SecureStorageService.saveUserId(dto.data.user.id);

    // 2. Fetch the full profile (login returns a partial user)
    final profileResponse = await _dio.get(ApiEndpoints.me);
    final profileBody = profileResponse.data as Map<String, dynamic>;
    final fullUser = UserModel.fromJson(
      profileBody['data'] as Map<String, dynamic>,
    );

    // 3. Persist and return
    await UserStorage.saveUser(fullUser);
    return LoginResult(
      user: fullUser,
      accountRestored: dto.data.accountRestored,
    );
  }

  // Get profile
  Future<UserModel?> getProfile() async {
    final response = await _dio.get(ApiEndpoints.me);
    final body = response.data as Map<String, dynamic>;
    final user = UserModel.fromJson(body['data'] as Map<String, dynamic>);
    await UserStorage.saveUser(user);
    return user;
  }

  // Reset password: request
  Future<void> requestResetPass(ResetPasswordRequest request) async {
    final response = await _dio.post(
      ApiEndpoints.forgotPasswordRequest,
      data: request.toJson(),
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    final otpResponse = SendOtpResponse.fromJson(response.data);
    await SecureStorageService.saveTransactionalToken(
      otpResponse.data.transactionalToken,
    );
    await SecureStorageService.saveOtpExpiryTime(
      DateTime.now()
          .add(Duration(seconds: otpResponse.data.expiresIn))
          .toIso8601String(),
    );
  }

  // Reset password: verify OTP
  Future<void> verifyResetPassOtp(VerifyOtpRequest request) async {
    final token = await SecureStorageService.getTransactionalToken();
    final response = await _dio.post(
      ApiEndpoints.forgotPasswordVerify,
      data: {'transactionalToken': token, 'code': request.code},
    );
    final dto = VerifyResponseDto.fromJson(response.data);
    await SecureStorageService.saveTransactionalToken(
      dto.data.transactionalToken,
    );
  }

  // Reset password: complete
  Future<void> resetPass(CreateNewPasswordReset request) async {
    final token = await SecureStorageService.getTransactionalToken();
    await _dio.post(
      ApiEndpoints.forgotPasswordReset,
      data: {'transactionalToken': token, 'newPassword': request.password},
    );
    await SecureStorageService.deleteTransactionalToken();
  }
}
