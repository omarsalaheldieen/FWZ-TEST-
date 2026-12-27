import 'dart:async';
import 'dart:convert';

import 'package:fwz/core/cache/cache_first_load.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:fwz/data/models/settings/app_setting_model.dart';
import 'package:fwz/data/repositories/settings_repository.dart';
import 'package:material_ui/material_ui.dart';

/// GET /settings: maintenance mode, feature flags and tuning values for
/// the selected event. Fails open: maintenance off, every flag on.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider._();
  static final SettingsProvider instance = SettingsProvider._();

  final SettingsRepository _repo = SettingsRepository.instance;

  static const _cacheKey = 'settings_global_cache';

  bool _initialized = false;
  bool get isInitialized => _initialized;

  Map<String, dynamic> _values = {};

  /// Event the values are scoped to; null = global values only.
  String? _eventId;
  String? get eventId => _eventId;

  int _generation = 0;

  /// Scope (event or global) + language the values were loaded for.
  final ShownFor _shown = ShownFor();

  /// True once app.maintenance is ON. Fail-open default: false.
  bool get isMaintenanceMode => _bool('app.maintenance', false);

  /// Home page: Activation Discovery section. Also gates whether
  /// ActivationsProvider.load()/reload() is ever called.
  bool get activationsEnabled => _bool('feature.activations.enabled', true);

  /// Home page: Raffles & Giveaways section. Also gates whether
  /// RafflesProvider.load()/reload() is ever called.
  bool get rafflesEnabled => _bool('feature.raffles.enabled', true);

  /// Home page: Active Quest card. Also gates whether
  /// QuestsProvider.load()/reload() is ever called.
  bool get questsEnabled => _bool('feature.quests.enabled', true);

  /// Event page: leaderboard section. Also gates the pull-to-refresh
  /// LeaderboardProvider.reload() call.
  bool get leaderboardEnabled => _bool('feature.leaderboard.enabled', true);

  /// Events home: the game card.
  bool get gamesEnabled => _bool('feature.games.enabled', true);

  /// Not wired to any screen yet.
  bool get prizesEnabled => _bool('feature.prizes.enabled', true);

  /// Not wired to any screen yet.
  bool get tournamentsEnabled => _bool('feature.tournaments.enabled', true);

  /// Raffle-win flicker duration in seconds (default 60).
  int get raffleFlickerDurationSeconds =>
      _int('raffle.flickerDurationSeconds', 60);

  /// Max activation queues a user can be in at once; null when unset or 0.
  int? get maxActivePerUser {
    final v = _int('activation.maxActivePerUser', 0);
    return v > 0 ? v : null;
  }

  /// Code-push patch users must restart into; 0 never forces a restart.
  int get codePushRequiredPatch => _int('app.codePush.requiredPatch', 0);

  bool _bool(String key, bool fallback) {
    final v = _values[key];
    return v is bool ? v : fallback;
  }

  int _int(String key, int fallback) {
    final v = _values[key];
    return v is int ? v : fallback;
  }

  /// Scopes the values to [eventId] (GET /settings?eventId=X) and refetches.
  Future<void> scopeToEvent(String? eventId) {
    if (eventId == _eventId && _initialized) return Future.value();
    _eventId = eventId;
    return fetchSettings();
  }

  /// Restores the last global values saved on this device; false when none.
  bool loadCached() {
    final values = _readCache();
    if (values == null) return false;
    _values = values;
    _initialized = true;
    return true;
  }

  static Map<String, dynamic>? _readCache() {
    final raw = AppStorage.prefs.getString(_cacheKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveCache() async {
    try {
      await AppStorage.prefs.setString(_cacheKey, jsonEncode(_values));
    } catch (_) {
      // Non-fatal; ignored.
    }
  }

  /// The saved copy at once; the server only past 5 min. [force] always
  /// asks the server. Global values are mirrored to prefs for the next launch.
  Future<void> fetchSettings({bool force = false}) async {
    final generation = ++_generation;
    // A newer scope's load wins.
    bool isCurrent() => generation == _generation;
    final eventId = _eventId;
    await loadCacheFirst<List<AppSettingModel>>(
      peek: () => _repo.peekSettings(eventId: eventId),
      peekSync: () => _repo.peekSettingsSync(eventId: eventId),
      fetch: (force) => _repo.getSettings(eventId: eventId, force: force),
      hasData: _shown.matches(eventId),
      isCurrent: isCurrent,
      force: force,
      apply: (settings, {required fromCache}) {
        _values = {for (final s in settings) s.key: s.value};
        _shown.mark(eventId);
        if (eventId == null) unawaited(_saveCache());
        _initialized = true;
        notifyListeners();
      },
      onError: (e, st, {required hadData}) {
        // Fail open: keep the last known values instead of clearing them.
        AppLogger().error(
          '[SettingsProvider] fetchSettings failed — failing open',
          e,
          st,
        );
      },
    );
    if (!isCurrent()) return;
    _initialized = true;
    notifyListeners();
  }

  /// Flags fall back to defaults until refetched.
  void reset() {
    _generation++;
    _initialized = false;
    _values = {};
    _shown.clear();
    notifyListeners();
  }
}
