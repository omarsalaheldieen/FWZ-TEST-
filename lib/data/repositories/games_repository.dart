import 'dart:convert';

import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:fwz/data/models/games/shake_well_progress.dart';

/// Game data, on the phone per account. The backend has no address for it
/// yet; when it has one, only this class changes.
class GamesRepository {
  GamesRepository._();
  static final GamesRepository instance = GamesRepository._();

  static const _shakeWell = 'shake_well';

  String get _account => ApiCache.instance.account ?? 'guest';

  ShakeWellProgress get shakeWell {
    final saved = AppStorage.getGameData(_shakeWell, _account);
    if (saved == null) return const ShakeWellProgress();
    try {
      return ShakeWellProgress.fromJson(
        jsonDecode(saved) as Map<String, dynamic>,
      );
    } catch (e, st) {
      AppLogger().error('[GamesRepository] unreadable progress', e, st);
      return const ShakeWellProgress();
    }
  }

  Future<void> saveShakeWell(ShakeWellProgress progress) =>
      AppStorage.setGameData(
        _shakeWell,
        _account,
        jsonEncode(progress.toJson()),
      );
}
