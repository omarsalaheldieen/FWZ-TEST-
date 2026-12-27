import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class EngagementAnalytics {
  EngagementAnalytics._();

  static const String _onboardingCompleted = 'onboarding_completed';
  static const String _onboardingSkipped = 'onboarding_skipped';

  static const String _tabSwitched = 'tab_switched';
  static const String _qrOpened = 'qr_opened';

  static const String _profileUpdated = 'profile_updated';
  static const String _contactChanged = 'contact_changed';
  static const String _deviceRemoved = 'device_removed';

  static const String _languageChanged = 'language_change';
  static const String _themeChanged = 'theme_changed';

  // Our request only; the OS never reports whether the user rated.
  static const String _appReviewRequested = 'app_review_requested';
  static const String _appReviewSkipped = 'app_review_skipped';

  /// Logs a screen view; [screenName] is the route path.
  static Future<void> logScreenView(String screenName) async {
    try {
      await AnalyticsDispatcher.analytics.logScreenView(
        screenName: screenName,
        screenClass: screenName,
      );
    } catch (_) {}
    try {
      await AnalyticsDispatcher.postHog.screen(screenName: screenName);
    } catch (_) {}
  }

  static Future<void> logOnboardingCompleted() =>
      AnalyticsDispatcher.capture(_onboardingCompleted);

  static Future<void> logOnboardingSkipped({required int atPage}) =>
      AnalyticsDispatcher.capture(_onboardingSkipped, <String, Object>{
        'at_page': atPage,
      });

  static Future<void> logTabSwitched({required String tab}) =>
      AnalyticsDispatcher.capture(_tabSwitched, <String, Object>{'tab': tab});

  static Future<void> logQrOpened() => AnalyticsDispatcher.capture(_qrOpened);

  static Future<void> logProfileUpdated({required String field}) =>
      AnalyticsDispatcher.capture(_profileUpdated, <String, Object>{
        'field': field,
      });

  static Future<void> logContactChanged({required String type}) =>
      AnalyticsDispatcher.capture(_contactChanged, <String, Object>{
        'type': type,
      });

  static Future<void> logDeviceRemoved() =>
      AnalyticsDispatcher.capture(_deviceRemoved);

  static Future<void> logLanguageChange({required String languageCode}) =>
      AnalyticsDispatcher.capture(_languageChanged, <String, Object>{
        'language': languageCode,
      });

  static Future<void> logThemeChanged({required String theme}) =>
      AnalyticsDispatcher.capture(_themeChanged, <String, Object>{
        'theme': theme,
      });

  /// Handed off to the OS review flow (not proof the user saw or rated it).
  static Future<void> logAppReviewRequested() =>
      AnalyticsDispatcher.capture(_appReviewRequested);

  /// Didn't hand off to the OS review flow; [reason] is 'already_handled',
  /// 'unavailable' or 'error'.
  static Future<void> logAppReviewSkipped({required String reason}) =>
      AnalyticsDispatcher.capture(_appReviewSkipped, <String, Object>{
        'reason': reason,
      });
}
