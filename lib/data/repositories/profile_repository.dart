import 'package:dio/dio.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/storage/user_storage.dart';
import 'package:fwz/data/models/auth/logout_request.dart';
import 'package:fwz/data/models/user/change_contact_request.dart';
import 'package:fwz/data/models/user/change_password_request.dart';
import 'package:fwz/data/models/user/session_model.dart';
import 'package:fwz/data/models/user/update_profile_request.dart';
import 'package:fwz/data/models/user/upload_model.dart';
import 'package:fwz/data/models/user/user_model.dart';

class ProfileRepository {
  static final instance = ProfileRepository._();
  ProfileRepository._();

  final Dio _dio = DioClient.dio;

  /// GET /me
  Future<UserModel> getProfile() async {
    final response = await _dio.get(ApiEndpoints.me);
    final body = response.data as Map<String, dynamic>;
    final user = UserModel.fromJson(body['data'] as Map<String, dynamic>);
    await UserStorage.saveUser(user);
    return user;
  }

  /// PATCH /me
  Future<UserModel> updateProfile(UpdateProfileRequest request) async {
    final response = await _dio.patch(ApiEndpoints.me, data: request.toJson());
    final body = response.data as Map<String, dynamic>;
    final user = UserModel.fromJson(body['data'] as Map<String, dynamic>);
    await UserStorage.saveUser(user);
    return user;
  }

  /// POST /me/change-password
  Future<void> changePassword(ChangePasswordRequest request) async {
    await _dio.post(ApiEndpoints.changePassword, data: request.toJson());
  }

  /// POST /auth/logout
  Future<void> logout() async {
    final refreshToken = await SecureStorageService.getRefreshToken();
    if (refreshToken != null) {
      try {
        await _dio.post(
          ApiEndpoints.logout,
          data: LogoutRequest(refreshToken: refreshToken).toJson(),
        );
      } catch (_) {
        // Clear locally anyway; the session is dead either way.
      }
    }
    await SecureStorageService.clearTokens();
    await UserStorage.clearUser();
  }

  /// GET /auth/sessions
  Future<List<SessionModel>> getSessions() async {
    final response = await _dio.get(ApiEndpoints.sessions);
    final body = response.data as Map<String, dynamic>;
    final List<dynamic> data = body['data'] as List<dynamic>;
    return data
        .map((e) => SessionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// DELETE /auth/sessions/:id
  Future<void> revokeSession(String sessionId) async {
    await _dio.delete('${ApiEndpoints.sessions}/$sessionId');
  }

  /// POST /auth/logout/all
  Future<void> revokeAllSessions() async {
    try {
      await _dio.post(ApiEndpoints.logoutAll);
    } catch (_) {
      // Even if the API fails, assume sessions are invalid or unusable.
    }

    // Ensure local state is always cleared
    await SecureStorageService.clearTokens();
    await UserStorage.clearUser();
  }

  /// POST /me/email/change
  Future<void> changeEmail(ChangeEmailRequest request) async {
    await _dio.post(ApiEndpoints.changeEmail, data: request.toJson());
  }

  /// POST /me/email/change/confirm
  Future<void> confirmEmailChange(ConfirmContactChangeRequest request) async {
    await _dio.post(ApiEndpoints.confirmEmail, data: request.toJson());
  }

  /// POST /me/phone/change
  Future<void> changePhone(ChangePhoneRequest request) async {
    await _dio.post(ApiEndpoints.changePhone, data: request.toJson());
  }

  /// POST /me/phone/change/confirm
  Future<void> confirmPhoneChange(ConfirmContactChangeRequest request) async {
    await _dio.post(ApiEndpoints.confirmPhone, data: request.toJson());
  }

  /// POST /auth/reauth/verify/password
  Future<void> reauthWithPassword(ReauthPasswordRequest request) async {
    await _dio.post(ApiEndpoints.reauthPassword, data: request.toJson());
  }

  /// DELETE /me
  Future<void> deleteAccount() async {
    await _dio.delete(ApiEndpoints.me);
    await SecureStorageService.clearTokens();
    await UserStorage.clearUser();
  }

  /// POST /uploads — returns the file key for updateProfile(avatar: key).
  Future<UploadModel> uploadAvatar(String filePath) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'purpose': 'USER',
    });
    final response = await _dio.post(ApiEndpoints.uploads, data: formData);
    final body = response.data as Map<String, dynamic>;
    return UploadModel.fromJson(body['data'] as Map<String, dynamic>);
  }
}
