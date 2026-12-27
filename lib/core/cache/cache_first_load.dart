import 'package:fwz/core/cache/api_cache.dart';

/// Stale-while-revalidate load every cached provider uses. Returns true
/// when fresh data was applied; [isCurrent] drops late results.
/// [peekSync] (memory only) is tried before any await, so a copy in memory
/// lands in the same frame the provider was emptied; [peek] reads the disk
/// on a miss.
Future<bool> loadCacheFirst<T>({
  required Future<Cached<T>?> Function() peek,
  Cached<T>? Function()? peekSync,
  required Future<T> Function(bool force) fetch,
  required bool hasData,
  required bool Function() isCurrent,
  required void Function(T data, {required bool fromCache}) apply,
  required void Function(Object error, StackTrace st, {required bool hadData})
  onError,
  bool force = false,
}) async {
  var applied = false;
  if (!hasData && !force) {
    final cached = peekSync?.call() ?? await peek();
    if (!isCurrent()) return false;
    if (cached != null) {
      apply(cached.data, fromCache: !cached.isFresh);
      applied = true;
      if (cached.isFresh) return true;
    }
  }
  try {
    final data = await fetch(force);
    if (!isCurrent()) return false;
    apply(data, fromCache: false);
    return true;
  } catch (e, st) {
    if (!isCurrent()) return false;
    onError(e, st, hadData: hasData || applied);
    return false;
  }
}

/// What on-screen data belongs to: a scope (usually the event id) and the
/// language it was loaded in.
class ShownFor {
  String? _key;

  static String _keyOf(String? scope) =>
      '${scope ?? ''}|${ApiCache.instance.lang}';

  bool matches([String? scope]) => _key == _keyOf(scope);

  void mark([String? scope]) => _key = _keyOf(scope);

  void clear() => _key = null;
}
