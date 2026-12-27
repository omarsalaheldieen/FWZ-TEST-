import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fwz/core/cache/cache_key.dart';
import 'package:fwz/core/cache/cache_policy.dart';
import 'package:fwz/core/cache/cache_store.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/core/network/interceptors/request_throttle_interceptor.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

/// A saved copy handed to a provider.
class Cached<T> {
  const Cached({
    required this.data,
    required this.savedAt,
    required this.isFresh,
  });

  final T data;
  final DateTime savedAt;

  /// Inside the policy's `freshFor`: no request is needed.
  final bool isFresh;
}

/// App-wide stale-while-revalidate cache for read-mostly GETs (memory
/// LRU plus files). Fails open: without [init] every call is network.
class ApiCache {
  ApiCache._();
  static final ApiCache instance = ApiCache._();

  static const _buildPrefsKey = 'api_cache_build';

  /// Floor between two real requests for the same response, forced or not.
  /// Invalidations delete the copy, so the app's own changes show at once.
  static const minRequestInterval = Duration(seconds: 10);

  final CacheStore _store = CacheStore();
  String _build = '0';
  String? _account;

  /// Bumped by clears, invalidations and account changes: responses started
  /// before are returned to their caller but not saved.
  int _writeGeneration = 0;

  /// Cache hash → body future of the request already on its way.
  final Map<String, Future<Map<String, dynamic>>> _inFlight = {};

  // Setup
  /// Called once in main() after AppStorage.init(). An app update (new
  /// build number) drops every saved entry: models may read a new shape.
  Future<void> init() async {
    try {
      final results = await Future.wait([
        PackageInfo.fromPlatform(),
        getApplicationSupportDirectory(),
      ]);
      _build = (results[0] as PackageInfo).buildNumber;
      final support = results[1] as Directory;
      final dir = Directory('${support.path}/api_cache');

      if (AppStorage.prefs.getString(_buildPrefsKey) != _build) {
        if (dir.existsSync()) {
          // Rename now (instant), delete in the background.
          final old = await dir.rename(
            '${support.path}/api_cache_old_'
            '${DateTime.now().millisecondsSinceEpoch}',
          );
          unawaited(old.delete(recursive: true).catchError((_) => old));
        }
        await AppStorage.prefs.setString(_buildPrefsKey, _build);
        log.info('[ApiCache] new build $_build — cache reset');
      }
      await dir.create(recursive: true);
      _store.attach(dir);
    } catch (e, st) {
      log.error('[ApiCache] init failed — running without cache', e, st);
    }
  }

  /// The signed-in user id, or null for a guest. Keys of account-scoped
  /// entries carry it, so one account never reads another's entries.
  void setAccount(String? userId) {
    final next = (userId == null || userId.isEmpty) ? null : userId;
    if (next == _account) return;
    _account = next;
    _invalidateInFlight();
  }

  /// Requests in flight finish for their callers but are not saved, and
  /// later fetches never join them.
  void _invalidateInFlight() {
    _writeGeneration++;
    _inFlight.clear();
    // The 10 s request floor must not hand back an answer from before
    // either.
    RequestThrottleInterceptor.clear();
  }

  String? get account => _account;

  // Log labels
  /// Where a response belongs, for logs: `events/<eventId>/quests` for an
  /// event's data (the id already in the request), `general/events` for
  /// the rest.
  static String where(String path, [Map<String, dynamic>? query]) {
    final name = path.startsWith('/') ? path.substring(1) : path;
    final eventId = query?['eventId']?.toString();
    if (eventId == null || eventId.isEmpty) return 'general/$name';
    return 'events/$eventId/$name';
  }

  /// [where] for a clear: one event, or `all events/<path>`.
  static String _clearing(String path, String? eventId) => eventId == null
      ? 'all events/${path.startsWith('/') ? path.substring(1) : path}'
      : where(path, {'eventId': eventId});

  /// Language responses are requested and keyed in: the same value
  /// LocaleInterceptor sends as Accept-Language.
  String get lang => AppStorage.getLanguageCode() ?? 'en';

  /// Post-frame housekeeping: expired entries, size cap.
  Future<void> sweep() => _store.sweep();

  // Keys
  CacheKey keyFor(
    CachePolicy policy,
    String path, [
    Map<String, dynamic>? query,
  ]) {
    return buildCacheKey(
      build: _build,
      account: policy.scope == CacheScope.public
          ? cachePublicAccount
          : (_account ?? 'guest'),
      path: path,
      query: query,
      lang: lang,
    );
  }

  // Read
  /// The saved copy, or null. Never touches the network. An entry past
  /// `keepFor`, or one [parse] rejects, is deleted.
  Future<Cached<T>?> peek<T>(
    CachePolicy policy,
    String path,
    Map<String, dynamic>? query,
    T Function(Map<String, dynamic> body) parse,
  ) async {
    if (!_store.isAttached) return null;
    final key = keyFor(policy, path, query);
    final entry = await _store.read(key.hash);
    if (entry == null) return null;
    final result = _toCached(policy, key, entry, parse, where(path, query));
    if (result.drop) await _store.delete(key.hash);
    return result.cached;
  }

  /// [peek] from memory only, with no await: a provider can restore a
  /// saved copy in the same frame it was emptied (event switch). Null when
  /// the entry is not in memory; [peek] then reads the disk.
  Cached<T>? peekSync<T>(
    CachePolicy policy,
    String path,
    Map<String, dynamic>? query,
    T Function(Map<String, dynamic> body) parse,
  ) {
    if (!_store.isAttached) return null;
    final key = keyFor(policy, path, query);
    final entry = _store.readMemory(key.hash);
    if (entry == null) return null;
    final result = _toCached(policy, key, entry, parse, where(path, query));
    if (result.drop) unawaited(_store.delete(key.hash));
    return result.cached;
  }

  /// [entry] as a [Cached]; `drop` when it is past `keepFor` or [parse]
  /// rejects it (the caller deletes it).
  ({Cached<T>? cached, bool drop}) _toCached<T>(
    CachePolicy policy,
    CacheKey key,
    CacheEntry entry,
    T Function(Map<String, dynamic> body) parse,
    String label,
  ) {
    final age = DateTime.now().difference(entry.savedAt);
    if (age > policy.keepFor) return (cached: null, drop: true);
    try {
      return (
        cached: Cached(
          data: parse(entry.body),
          savedAt: entry.savedAt,
          // A savedAt in the future (clock moved back) is never fresh.
          isFresh: !age.isNegative && age < policy.freshFor,
        ),
        drop: false,
      );
    } catch (e) {
      log.warning('[ApiCache] dropped(corrupt) $label: ${e.runtimeType}');
      return (cached: null, drop: true);
    }
  }

  /// The saved copy when fresh, else one GET whose body is saved. [force]
  /// skips the fresh window only; [live] also skips the floor and joining.
  Future<T> fetch<T>(
    CachePolicy policy,
    String path,
    Map<String, dynamic>? query,
    T Function(Map<String, dynamic> body) parse, {
    bool force = false,
    bool live = false,
  }) async {
    final label = where(path, query);
    if (live) {
      log.debug('[ApiCache] live $label');
      final key = keyFor(policy, path, query);
      return parse(await _request(policy, key, query, live: true));
    }
    final cached = await peek(policy, path, query, parse);
    if (cached != null) {
      final age = DateTime.now().difference(cached.savedAt);
      if (!age.isNegative && age < minRequestInterval) {
        log.debug('[ApiCache] throttled $label (${age.inSeconds}s old)');
        return cached.data;
      }
      if (!force && cached.isFresh) {
        log.debug('[ApiCache] hit-fresh $label');
        return cached.data;
      }
    }
    log.debug(
      '[ApiCache] ${force
          ? 'forced'
          : cached == null
          ? 'miss'
          : 'hit-stale'} '
      '$label',
    );
    final key = keyFor(policy, path, query);
    final body = await (_inFlight[key.hash] ??= _start(policy, key, query));
    return parse(body);
  }

  /// Starts the shared request for [key]; it leaves [_inFlight] when done,
  /// unless an invalidation already replaced it with a newer one.
  Future<Map<String, dynamic>> _start(
    CachePolicy policy,
    CacheKey key,
    Map<String, dynamic>? query,
  ) {
    late final Future<Map<String, dynamic>> request;
    // Block body: an arrow would make the request wait on itself.
    request = _request(policy, key, query).whenComplete(() {
      if (identical(_inFlight[key.hash], request)) {
        _inFlight.remove(key.hash);
      }
    });
    return request;
  }

  Future<Map<String, dynamic>> _request(
    CachePolicy policy,
    CacheKey key,
    Map<String, dynamic>? query, {
    bool live = false,
  }) async {
    final generation = _writeGeneration;
    final response = await DioClient.dio.get<Map<String, dynamic>>(
      key.path,
      queryParameters: query,
      options: live
          ? Options(extra: {RequestThrottleInterceptor.bypass: true})
          : null,
    );
    final body = response.data ?? <String, dynamic>{};
    // Saved only under the language it was really sent in: a language
    // switch while the request waited must not file English under `ar`.
    final sentLang = response.requestOptions.headers['Accept-Language'];
    final sameLanguage = sentLang == key.lang && lang == key.lang;
    if (generation == _writeGeneration &&
        sameLanguage &&
        response.data != null &&
        _store.isAttached) {
      _store.write(
        key.hash,
        CacheEntry(
          raw: key.raw,
          savedAt: DateTime.now(),
          keepFor: policy.keepFor,
          etag: response.headers.value('etag'),
          body: body,
        ),
      );
      log.debug('[ApiCache] saved ${where(key.path, query)}');
    }
    return body;
  }

  // Invalidate
  /// Deletes every saved response of [path] (all queries, all accounts,
  /// both languages). The next load fetches. With [eventId], only that
  /// event's responses go: other events keep theirs.
  Future<void> invalidatePath(String path, {String? eventId}) async {
    _invalidateInFlight();
    final n = await _store.deleteWhere(
      (raw) => cacheKeyMatches(raw, path, eventId: eventId),
    );
    log.debug('[ApiCache] invalidated ${_clearing(path, eventId)} ($n)');
  }

  /// Deletes the saved copies of [path] only (socket patches already in
  /// memory). In-flight requests aren't saved; the 10 s floor stays.
  /// [eventId]: only that event's copies.
  Future<void> forgetPath(String path, {String? eventId}) async {
    _writeGeneration++;
    final n = await _store.deleteWhere(
      (raw) => cacheKeyMatches(raw, path, eventId: eventId),
    );
    log.debug('[ApiCache] forgot ${_clearing(path, eventId)} ($n)');
  }

  /// Deletes every entry of [scope]: sign-out / account change clears
  /// [CacheScope.account].
  Future<void> clearScope(CacheScope scope) async {
    _invalidateInFlight();
    const marker = '|$cachePublicAccount|';
    final n = await _store.deleteWhere(
      (raw) => scope == CacheScope.public
          ? raw.contains(marker)
          : !raw.contains(marker),
    );
    log.debug('[ApiCache] cleared ${scope.name} ($n)');
  }
}
