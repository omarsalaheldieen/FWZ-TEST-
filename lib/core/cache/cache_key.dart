import 'dart:convert';

import 'package:crypto/crypto.dart';

/// A cache key: [raw] is readable (logs, invalidation by path), [hash] is
/// the file name.
class CacheKey {
  const CacheKey._(this.raw, this.hash, this.path, this.lang);

  /// `v{build}|{pub | userId | guest}|{path}?{sorted query}|{lang}`
  final String raw;

  /// SHA-1 hex of [raw].
  final String hash;

  /// Endpoint path, for logs (never contains the user id).
  final String path;

  /// Language the entry is for (the request's Accept-Language).
  final String lang;
}

/// Builds the key for one GET. Query keys are sorted and null values
/// dropped, so the same request always maps to the same entry.
CacheKey buildCacheKey({
  required String build,
  required String account,
  required String path,
  Map<String, dynamic>? query,
  required String lang,
}) {
  final entries =
      (query ?? const <String, dynamic>{}).entries
          .where((e) => e.value != null)
          .toList()
        ..sort((a, b) => a.key.compareTo(b.key));
  final q = entries.map((e) => '${e.key}=${e.value}').join('&');
  final raw = 'v$build|$account|$path?$q|$lang';
  return CacheKey._(raw, sha1.convert(utf8.encode(raw)).toString(), path, lang);
}

/// Prefix every key of [path] contains, whatever the query: `|/events?`.
/// `/events` never matches `/events/abc`.
String cachePathMarker(String path) => '|$path?';

/// Whether readable key [raw] is a response of [path]; with [eventId], only
/// the one whose query has exactly `eventId=<eventId>` (never a prefix of
/// another id), plus the ones saved with no event at all (they may hold
/// that event's data too).
bool cacheKeyMatches(String raw, String path, {String? eventId}) {
  final marker = cachePathMarker(path);
  final start = raw.indexOf(marker);
  if (start < 0) return false;
  if (eventId == null) return true;
  final queryStart = start + marker.length;
  final queryEnd = raw.indexOf('|', queryStart);
  final query = raw.substring(
    queryStart,
    queryEnd < 0 ? raw.length : queryEnd,
  );
  final params = query.split('&');
  return params.contains('eventId=$eventId') ||
      !params.any((p) => p.startsWith('eventId='));
}

/// Account segment of public keys.
const cachePublicAccount = 'pub';
