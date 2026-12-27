import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class IdentityAnalytics {
  IdentityAnalytics._();

  static const String _propLanguage = 'language';
  static const String _propCountry = 'country';
  static const String _propAccountType = 'account_type';
  static const String _propAppVersion = 'app_version';

  /// PostHog's person label key (PostHog only, never sent to Firebase).
  static const String _propName = 'name';

  /// Identifies the user on both backends ([username] goes to PostHog only).
  static Future<void> setUser({
    required String userId,
    String? username,
    String? country,
    String? accountType,
    String? appVersion,
  }) async {
    try {
      await AnalyticsDispatcher.analytics.setUserId(id: userId);
      if (country != null) {
        await AnalyticsDispatcher.analytics.setUserProperty(
          name: _propCountry,
          value: country,
        );
      }
      if (accountType != null) {
        await AnalyticsDispatcher.analytics.setUserProperty(
          name: _propAccountType,
          value: accountType,
        );
      }
      if (appVersion != null) {
        await AnalyticsDispatcher.analytics.setUserProperty(
          name: _propAppVersion,
          value: appVersion,
        );
      }
    } catch (_) {}

    try {
      AnalyticsDispatcher.postHogUserId = userId;
      await AnalyticsDispatcher.postHog.identify(
        userId: userId,
        userProperties: <String, Object>{
          if (username != null && username.isNotEmpty) _propName: username,
          _propCountry: ?country,
          _propAccountType: ?accountType,
          _propAppVersion: ?appVersion,
        },
      );
    } catch (_) {}
  }

  /// Clears identity on both backends; PostHog also rotates its anonymous id.
  static Future<void> clearUser() async {
    try {
      await AnalyticsDispatcher.analytics.setUserId(id: null);
    } catch (_) {}

    try {
      AnalyticsDispatcher.postHogUserId = null;
      await AnalyticsDispatcher.postHog.reset();
    } catch (_) {}
  }

  static Future<void> setUserLanguage(String languageCode) async {
    try {
      await AnalyticsDispatcher.analytics.setUserProperty(
        name: _propLanguage,
        value: languageCode,
      );
    } catch (_) {}

    try {
      // Same id: only updates properties. Skipped when nobody is identified.
      final userId = AnalyticsDispatcher.postHogUserId;
      if (userId != null) {
        await AnalyticsDispatcher.postHog.identify(
          userId: userId,
          userProperties: <String, Object>{_propLanguage: languageCode},
        );
      }
    } catch (_) {}
  }
}
