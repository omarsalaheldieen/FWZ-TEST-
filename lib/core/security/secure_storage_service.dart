import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fwz/core/security/jwt_expiry.dart';

class SecureStorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // Keys
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  // Access token expiry on this device's clock (ms since epoch).
  static const _accessExpiresAtKey = 'access_token_expires_at';
  static const _userIdKey = 'user_id';

  // Save
  static Future<void> saveAccessToken(String token) async {
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: token),
      _writeAccessExpiry(token),
    ]);
  }

  static Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _refreshTokenKey, value: token);
  }

  static Future<void> saveUserId(String id) async {
    await _storage.write(key: _userIdKey, value: id);
  }

  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: accessToken),
      _storage.write(key: _refreshTokenKey, value: refreshToken),
      _writeAccessExpiry(accessToken),
    ]);
  }

  /// Null value deletes the key (token without an `exp` claim).
  static Future<void> _writeAccessExpiry(String token) {
    final expiresAt = JwtExpiry.localExpiry(token, DateTime.now());
    return _storage.write(
      key: _accessExpiresAtKey,
      value: expiresAt?.millisecondsSinceEpoch.toString(),
    );
  }

  // Read
  static Future<String?> getAccessToken() async {
    return _storage.read(key: _accessTokenKey);
  }

  static Future<String?> getRefreshToken() async {
    return _storage.read(key: _refreshTokenKey);
  }

  /// When [accessToken] expires on this device's clock. Tokens saved before
  /// the expiry was stored fall back to their `exp` claim.
  static Future<DateTime?> getAccessTokenExpiry(String accessToken) async {
    final saved = int.tryParse(
      await _storage.read(key: _accessExpiresAtKey) ?? '',
    );
    if (saved != null) return DateTime.fromMillisecondsSinceEpoch(saved);
    final claims = JwtExpiry.claims(accessToken);
    if (claims == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(claims.exp * 1000);
  }

  static Future<String?> getUserId() async {
    return _storage.read(key: _userIdKey);
  }

  /// Clear everything (logout)
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  /// Clear only access + refresh tokens (leaves other keys intact)
  static Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
      _storage.delete(key: _accessExpiresAtKey),
    ]);
  }

  static const _transactionalTokenKey = 'transactional_token';

  static Future<void> saveTransactionalToken(String token) async {
    await _storage.write(key: _transactionalTokenKey, value: token);
  }

  static Future<String?> getTransactionalToken() async {
    return _storage.read(key: _transactionalTokenKey);
  }

  static Future<void> deleteTransactionalToken() async {
    await _storage.delete(key: _transactionalTokenKey);
  }

  static Future<void> saveOtpExpiryTime(String time) async {
    await _storage.write(key: 'otp_expiry_time', value: time);
  }

  static Future<String?> getOtpExpiryTime() async {
    return await _storage.read(key: 'otp_expiry_time');
  }

  static Future<void> deleteOtpExpiryTime() async {
    return await _storage.delete(key: 'otp_expiry_time');
  }
}
