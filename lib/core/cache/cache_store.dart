import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:fwz/core/services/logger/log.dart';

/// One saved response.
class CacheEntry {
  const CacheEntry({
    required this.raw,
    required this.savedAt,
    required this.keepFor,
    required this.body,
    this.etag,
  });

  /// Readable key (see `CacheKey.raw`).
  final String raw;
  final DateTime savedAt;
  final Duration keepFor;
  final String? etag;

  /// The raw response JSON, exactly as the server sent it.
  final Map<String, dynamic> body;
}

/// What the index knows about a file without reading its body.
class _Meta {
  _Meta(this.raw, this.savedAt, this.keepFor, this.size);
  final String raw;
  final DateTime savedAt;
  final Duration keepFor;
  int size;
}

/// Memory LRU in front of one file per entry: a JSON header line, then
/// the body, so housekeeping never decodes bodies.
class CacheStore {
  /// Holds several events' sections, so returning to one restores from
  /// memory in the same frame.
  static const _memoryLimit = 200;

  /// Memory cap by size too (saved JSON text, about the decoded size), so
  /// a few large lists can't fill RAM on low-end phones.
  static const _memoryMaxChars = 8 * 1024 * 1024;
  static const _maxDiskBytes = 10 * 1024 * 1024;

  /// Bodies larger than this are decoded off the UI isolate.
  static const _isolateThreshold = 100 * 1024;

  Directory? _dir;
  final LinkedHashMap<String, CacheEntry> _memory = LinkedHashMap();

  /// hash → JSON text length of each entry in [_memory].
  final Map<String, int> _memorySizes = {};
  int _memoryChars = 0;

  /// hash → header; null until [_ensureIndex] scanned the folder.
  Map<String, _Meta>? _index;
  Future<void>? _indexing;

  bool get isAttached => _dir != null;

  void attach(Directory dir) => _dir = dir;

  File _file(String hash) => File('${_dir!.path}/$hash.json');

  // Read
  /// The entry when it is in memory, else null. Never reads the disk.
  CacheEntry? readMemory(String hash) {
    final cached = _memory.remove(hash);
    if (cached == null) return null;
    _memory[hash] = cached; // most recently used
    return cached;
  }

  Future<CacheEntry?> read(String hash) async {
    final cached = _memory.remove(hash);
    if (cached != null) {
      _memory[hash] = cached; // most recently used
      return cached;
    }
    if (_dir == null) return null;

    final file = _file(hash);
    try {
      if (!file.existsSync()) return null;
      final text = await file.readAsString();
      final split = text.indexOf('\n');
      if (split < 0) throw const FormatException('no header line');
      final header =
          jsonDecode(text.substring(0, split)) as Map<String, dynamic>;
      final bodyText = text.substring(split + 1);
      final body = bodyText.length > _isolateThreshold
          ? await compute(_decodeMap, bodyText)
          : _decodeMap(bodyText);
      final entry = CacheEntry(
        raw: header['raw'] as String,
        savedAt: DateTime.fromMillisecondsSinceEpoch(
          header['savedAt'] as int,
          isUtc: true,
        ),
        keepFor: Duration(milliseconds: header['keepMs'] as int),
        etag: header['etag'] as String?,
        body: body,
      );
      _remember(hash, entry, bodyText.length);
      return entry;
    } catch (e) {
      log.warning('[ApiCache] dropped(corrupt) $hash: ${e.runtimeType}');
      await delete(hash);
      return null;
    }
  }

  // Write
  /// Saves [entry] in memory at once and on disk in the background.
  /// A failed disk write is logged and ignored.
  void write(String hash, CacheEntry entry) {
    final bodyText = jsonEncode(entry.body);
    _remember(hash, entry, bodyText.length);
    if (_dir == null) return;
    unawaited(_writeFile(hash, entry, bodyText));
  }

  Future<void> _writeFile(
    String hash,
    CacheEntry entry,
    String bodyText,
  ) async {
    try {
      final header = jsonEncode({
        'raw': entry.raw,
        'savedAt': entry.savedAt.toUtc().millisecondsSinceEpoch,
        'keepMs': entry.keepFor.inMilliseconds,
        'etag': entry.etag,
      });
      final text = '$header\n$bodyText';
      final tmp = File('${_dir!.path}/$hash.tmp');
      await tmp.writeAsString(text, flush: true);
      await tmp.rename(_file(hash).path); // atomic replace
      _index?[hash] = _Meta(
        entry.raw,
        entry.savedAt,
        entry.keepFor,
        text.length,
      );
    } catch (e) {
      log.warning('[ApiCache] write failed $hash: ${e.runtimeType}');
    }
  }

  void _remember(String hash, CacheEntry entry, int size) {
    _forgetMemory(hash);
    _memory[hash] = entry;
    _memorySizes[hash] = size;
    _memoryChars += size;
    // Oldest out first; the newest entry always stays.
    while (_memory.length > 1 &&
        (_memory.length > _memoryLimit || _memoryChars > _memoryMaxChars)) {
      _forgetMemory(_memory.keys.first);
    }
  }

  void _forgetMemory(String hash) {
    _memory.remove(hash);
    _memoryChars -= _memorySizes.remove(hash) ?? 0;
  }

  // Delete
  Future<void> delete(String hash) async {
    _forgetMemory(hash);
    _index?.remove(hash);
    if (_dir == null) return;
    try {
      final file = _file(hash);
      if (file.existsSync()) await file.delete();
    } catch (e) {
      log.warning('[ApiCache] delete failed $hash: $e');
    }
  }

  /// Deletes every entry whose readable key matches [test].
  Future<int> deleteWhere(bool Function(String raw) test) async {
    final hashes = <String>{
      for (final e in _memory.entries)
        if (test(e.value.raw)) e.key,
    };
    // Out of memory before the first await: a peekSync meanwhile must not
    // return an entry that is being deleted.
    for (final hash in hashes) {
      _forgetMemory(hash);
    }
    await _ensureIndex();
    for (final e in (_index ?? const <String, _Meta>{}).entries) {
      if (test(e.value.raw)) hashes.add(e.key);
    }
    for (final hash in hashes) {
      await delete(hash);
    }
    return hashes.length;
  }

  // Housekeeping
  /// Builds the index (reading headers only), deletes expired entries and
  /// leftover temp files, then the oldest entries while over the size cap.
  Future<void> sweep() async {
    await _ensureIndex();
    final index = _index;
    if (index == null) return;
    final now = DateTime.now();
    for (final e in index.entries.toList()) {
      if (now.difference(e.value.savedAt) > e.value.keepFor) {
        await delete(e.key);
      }
    }
    var total = index.values.fold<int>(0, (sum, m) => sum + m.size);
    if (total <= _maxDiskBytes) return;
    final byAge = index.entries.toList()
      ..sort((a, b) => a.value.savedAt.compareTo(b.value.savedAt));
    for (final e in byAge) {
      if (total <= _maxDiskBytes) break;
      total -= e.value.size;
      await delete(e.key);
    }
  }

  Future<void> _ensureIndex() {
    if (_index != null || _dir == null) return Future.value();
    return _indexing ??= _scan().whenComplete(() => _indexing = null);
  }

  Future<void> _scan() async {
    final index = <String, _Meta>{};
    try {
      await for (final item in _dir!.list()) {
        if (item is! File) continue;
        final name = item.uri.pathSegments.last;
        if (name.endsWith('.tmp')) {
          await item.delete().catchError((_) => item);
          continue;
        }
        if (!name.endsWith('.json')) continue;
        final hash = name.substring(0, name.length - 5);
        try {
          final line = await item
              .openRead()
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .first;
          final header = jsonDecode(line) as Map<String, dynamic>;
          index[hash] = _Meta(
            header['raw'] as String,
            DateTime.fromMillisecondsSinceEpoch(
              header['savedAt'] as int,
              isUtc: true,
            ),
            Duration(milliseconds: header['keepMs'] as int),
            await item.length(),
          );
        } catch (_) {
          await item.delete().catchError((_) => item);
        }
      }
    } catch (e) {
      log.warning('[ApiCache] index scan failed: $e');
    }
    _index = index;
  }
}

/// Top level so [compute] can run it on another isolate.
Map<String, dynamic> _decodeMap(String text) =>
    jsonDecode(text) as Map<String, dynamic>;
