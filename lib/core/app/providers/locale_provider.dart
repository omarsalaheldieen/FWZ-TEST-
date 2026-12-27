import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:material_ui/material_ui.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  LocaleProvider() {
    _loadSavedLanguage();
  }

  Locale get locale => _locale;

  Future<void> _loadSavedLanguage() async {
    final savedLanguage = AppStorage.getLanguageCode();
    if (savedLanguage != null) {
      _locale = Locale(savedLanguage);
      await AnalyticsService.setUserLanguage(savedLanguage);
      log.info('Loaded saved language: $savedLanguage');
      notifyListeners();
    }
  }

  Future<void> toggleLocale() async {
    _locale = _locale.languageCode == 'en'
        ? const Locale('ar')
        : const Locale('en');

    await AppStorage.setLanguageCode(_locale.languageCode);
    await AnalyticsService.logLanguageChange(
      languageCode: _locale.languageCode,
    );

    await AnalyticsService.setUserLanguage(_locale.languageCode);
    log.info('Language changed to: ${_locale.languageCode}');
    notifyListeners();
  }
}
