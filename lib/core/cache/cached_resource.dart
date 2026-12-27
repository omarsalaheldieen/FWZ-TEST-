import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/cache/cache_policy.dart';

export 'package:fwz/core/cache/api_cache.dart' show Cached;
export 'package:fwz/core/cache/cache_policy.dart' show CachePolicies;

/// A cached GET endpoint, declared once per repository resource.
class CachedResource<T> {
  const CachedResource({required this.policy, required this.parse});

  final CachePolicy policy;

  /// Builds the result from the whole response body (`{data, meta, ...}`).
  final T Function(Map<String, dynamic> body) parse;

  /// The saved copy (fresh or stale), or null. Never touches the network.
  Future<Cached<T>?> peek(String path, {Map<String, dynamic>? query}) =>
      ApiCache.instance.peek(policy, path, query, parse);

  /// [peek] from memory only (no await); null when not in memory.
  Cached<T>? peekSync(String path, {Map<String, dynamic>? query}) =>
      ApiCache.instance.peekSync(policy, path, query, parse);

  /// Fresh saved copy without a request, else the network (saved).
  /// [force]: always the network (10 s floor). [live]: no floor.
  Future<T> fetch(
    String path, {
    Map<String, dynamic>? query,
    bool force = false,
    bool live = false,
  }) => ApiCache.instance.fetch(
    policy,
    path,
    query,
    parse,
    force: force,
    live: live,
  );
}
