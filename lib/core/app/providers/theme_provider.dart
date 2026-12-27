import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:material_ui/material_ui.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;

  ThemeProvider() {
    _loadSavedTheme();
  }

  ThemeMode get themeMode => _themeMode;

  Future<void> _loadSavedTheme() async {
    _themeMode = AppStorage.getThemeMode();
    log.info('Loaded theme mode: ${_themeMode.name}');
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode mode) async {
    _themeMode = mode;
    await AppStorage.setThemeMode(mode);
    await AnalyticsService.logThemeChanged(theme: mode.name);
    log.info('Theme changed to: ${mode.name}');
    notifyListeners();
  }

  /// Convenience toggles
  Future<void> toggleDarkLight() async {
    if (_themeMode == ThemeMode.dark) {
      await setTheme(ThemeMode.light);
    } else {
      await setTheme(ThemeMode.dark);
    }
  }

  Future<void> useSystemTheme() async {
    await setTheme(ThemeMode.system);
  }
}
