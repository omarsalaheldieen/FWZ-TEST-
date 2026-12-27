import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppStorage {
  static late SharedPreferences _prefs;

  // Keys
  static const _languageKey = 'app_language';
  static const _themeModeKey = 'app_theme_mode';
  static const _firstLaunchKey = 'is_first_launch';
  static const _hasHandledReviewRequestKey = 'has_handled_review_request';
  static const _staffEventIdKey = 'staff_event_id';
  static const _staffCheckpointLabelKey = 'staff_checkpoint_label';
  static const _prizesPointsDayKey = 'prizes_points_day';
  static const _gamePrefix = 'game_';

  // Init
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Synchronous access to the initialized SharedPreferences instance.
  /// Only valid after [init] has been awaited (guaranteed by main.dart).
  static SharedPreferences get prefs => _prefs;

  // Language
  static String? getLanguageCode() {
    return _prefs.getString(_languageKey);
  }

  static Future<void> setLanguageCode(String code) async {
    await _prefs.setString(_languageKey, code);
  }

  // Theme
  /// Stored as light | dark | system; a fresh install defaults to dark.
  static ThemeMode getThemeMode() {
    final value = _prefs.getString(_themeModeKey);

    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.dark;
    }
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };

    await _prefs.setString(_themeModeKey, value);
  }

  // Onboarding
  static bool get isFirstLaunch => _prefs.getBool(_firstLaunchKey) ?? true;

  static Future<void> completeOnboarding() async {
    await _prefs.setBool(_firstLaunchKey, false);
  }

  // App review: one-shot "already handled" flag (see AppReviewService)
  static bool getHasHandledReviewRequest() {
    return _prefs.getBool(_hasHandledReviewRequestKey) ?? false;
  }

  static Future<void> setHasHandledReviewRequest() async {
    await _prefs.setBool(_hasHandledReviewRequestKey, true);
  }

  // Staff: the event the account manages and its entry checkpoint
  static String? getStaffEventId() => _prefs.getString(_staffEventIdKey);

  static Future<void> setStaffEventId(String? id) async {
    if (id == null) {
      await _prefs.remove(_staffEventIdKey);
    } else {
      await _prefs.setString(_staffEventIdKey, id);
    }
  }

  static String? getStaffCheckpointLabel() =>
      _prefs.getString(_staffCheckpointLabelKey);

  static Future<void> setStaffCheckpointLabel(String? label) async {
    if (label == null || label.isEmpty) {
      await _prefs.remove(_staffCheckpointLabelKey);
    } else {
      await _prefs.setString(_staffCheckpointLabelKey, label);
    }
  }

  // Prizes: local day (yyyy-MM-dd) the redemption points were loaded on;
  // PrizesProvider drops them once the day changes
  static DateTime? getPrizesPointsDay() {
    final value = _prefs.getString(_prizesPointsDayKey);
    return value == null ? null : DateTime.tryParse(value);
  }

  static Future<void> setPrizesPointsDay(DateTime? day) async {
    if (day == null) {
      await _prefs.remove(_prizesPointsDayKey);
    } else {
      final y = day.year.toString().padLeft(4, '0');
      final m = day.month.toString().padLeft(2, '0');
      final d = day.day.toString().padLeft(2, '0');
      await _prefs.setString(_prizesPointsDayKey, '$y-$m-$d');
    }
  }

  // Games: one JSON text per game and account
  static String? getGameData(String game, String account) =>
      _prefs.getString('$_gamePrefix${game}_$account');

  static Future<void> setGameData(
    String game,
    String account,
    String json,
  ) async {
    await _prefs.setString('$_gamePrefix${game}_$account', json);
  }

  // Utils
  static Future<void> clearAll() async {
    await _prefs.clear();
  }
}
