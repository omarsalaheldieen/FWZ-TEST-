import 'package:dio/dio.dart';
import 'package:fwz/core/config/app_config.dart';
import 'package:fwz/core/network/api_version.dart';
import 'package:fwz/core/network/interceptors/logging_interceptor.dart';
import 'package:fwz/core/network/overload/server_overload.dart';
import 'package:fwz/core/security/jwt_expiry.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/storage/user_storage.dart';
import 'package:fwz/data/models/user/user_model.dart';

/// Dio for boot-time auth only. No AuthInterceptor, so its refresh can't
/// race AppStateProvider's (refresh tokens rotate on every use).
Dio _buildBareDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl + ApiVersion.v1.value,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );
  // No ErrorInterceptor: isNetworkError() needs the raw DioExceptionType.
  // The overload guard still applies, so boot auth respects retryAfter.
  dio.interceptors.addAll([ServerOverloadInterceptor(), LoggingInterceptor()]);
  return dio;
}

class AuthService {
  final Dio _dio = _buildBareDio();

  /// Validates the stored access token via GET /me and saves the user.
  Future<bool> validateToken() async {
    try {
      final token = await freshAccessToken();
      if (token == null || token.isEmpty) return false;

      final response = await _dio.get(
        '/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final body = response.data as Map<String, dynamic>;
      if (response.statusCode == 200 && body['success'] == true) {
        final user = UserModel.fromJson(body['data'] as Map<String, dynamic>);
        await UserStorage.saveUser(user);
        return true;
      }

      return false;
    } on DioException catch (e) {
      // Offline, overloaded or a 5xx say nothing about the token: rethrow
      // so callers keep the session.
      if (isNetworkError(e) || ServerOverload.isOverloadError(e)) rethrow;
      if ((e.response?.statusCode ?? 0) >= 500) rethrow;
      return false;
    }
  }

  /// Returns true if this DioException was caused by a real network failure.
  static bool isNetworkError(DioException e) {
    return e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout;
  }

  static Future<bool>? _refreshInFlight;

  /// The last refresh token the server rejected: never sent again, so a dead
  /// session costs one refresh call, not one per failing request.
  static String? _rejectedRefreshToken;

  /// Refresh this long before the access token expires (or at half its
  /// lifetime when that is shorter).
  static const refreshBeforeExpiry = Duration(minutes: 1);

  /// The stored access token, refreshed first when it expires within
  /// [refreshBeforeExpiry]. Waits for a refresh already running, so no
  /// caller sends a token that is being replaced. When the refresh can't
  /// run (offline, overloaded, 5xx) the current token is returned and the
  /// 401 path in AuthInterceptor handles it.
  static Future<String?> freshAccessToken() async {
    final running = _refreshInFlight;
    if (running != null) {
      try {
        await running;
      } catch (_) {}
    }

    final token = await SecureStorageService.getAccessToken();
    if (token == null || token.isEmpty) return token;
    if (!await _expiresSoon(token)) return token;

    try {
      await AuthService().refreshToken();
    } catch (_) {}
    return SecureStorageService.getAccessToken();
  }

  static Future<bool> _expiresSoon(String token) async {
    final expiresAt = await SecureStorageService.getAccessTokenExpiry(token);
    if (expiresAt == null) return false;

    var margin = refreshBeforeExpiry;
    final lifetime = JwtExpiry.lifetime(token);
    if (lifetime != null && lifetime < margin * 2) margin = lifetime ~/ 2;

    return DateTime.now().isAfter(expiresAt.subtract(margin));
  }

  /// Refreshes both tokens with the stored refresh token. One request at a
  /// time app-wide: refresh tokens rotate, so concurrent callers share it.
  Future<bool> refreshToken() => _refreshInFlight ??= _refreshToken()
      .whenComplete(() => _refreshInFlight = null);

  Future<bool> _refreshToken() async {
    final refreshToken = await SecureStorageService.getRefreshToken();
    if (refreshToken == null) return false;
    if (refreshToken == _rejectedRefreshToken) return false;

    try {
      final response = await _dio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final body = response.data as Map<String, dynamic>;
      if (response.statusCode == 200 && body['success'] == true) {
        final data = body['data'] as Map<String, dynamic>;
        await SecureStorageService.saveTokens(
          accessToken: data['accessToken'] as String,
          refreshToken: data['refreshToken'] as String,
        );
        return true;
      }

      _rejectedRefreshToken = refreshToken;
      return false;
    } on DioException catch (e) {
      // Only a 4xx rejects the refresh token; offline, overloaded or a 5xx
      // say nothing about it, so callers keep the session.
      if (ServerOverload.isOverloadError(e)) rethrow;
      // 408 / 429 are "try later", not a rejected token.
      final status = e.response?.statusCode ?? 0;
      if (status < 400 || status >= 500) rethrow;
      if (status == 408 || status == 429) rethrow;
      _rejectedRefreshToken = refreshToken;
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    await SecureStorageService.clearAll();
    await UserStorage.clearUser();
  }
}
