import 'dart:convert';

/// Reads the expiry claims of a JWT access token (no signature check: the
/// server still decides; this only times the refresh).
abstract final class JwtExpiry {
  /// `exp` and `iat` (seconds since epoch) from the token payload, or null
  /// when the token isn't a JWT with an `exp` claim.
  static ({int exp, int? iat})? claims(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      if (payload is! Map<String, dynamic>) return null;
      final exp = payload['exp'];
      final iat = payload['iat'];
      if (exp is! num) return null;
      return (exp: exp.toInt(), iat: iat is num ? iat.toInt() : null);
    } catch (_) {
      return null;
    }
  }

  /// How long the token lives (`exp - iat`), or null without `iat`.
  static Duration? lifetime(String token) {
    final c = claims(token);
    final iat = c?.iat;
    if (c == null || iat == null || c.exp <= iat) return null;
    return Duration(seconds: c.exp - iat);
  }

  /// When the token expires on this device's clock, for a token received
  /// at [receivedAt]. Uses the lifetime when `iat` is present, so a wrong
  /// device clock doesn't matter; otherwise `exp` as is.
  static DateTime? localExpiry(String token, DateTime receivedAt) {
    final life = lifetime(token);
    if (life != null) return receivedAt.add(life);
    final c = claims(token);
    if (c == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(c.exp * 1000);
  }
}
