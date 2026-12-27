import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:fwz/core/config/app_config.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

/// Shared Firebase Analytics + PostHog plumbing for the analytics files.
class AnalyticsDispatcher {
  AnalyticsDispatcher._();

  static final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static final Posthog postHog = Posthog();

  /// The PostHog id currently identified (lets setUserLanguage re-identify).
  static String? postHogUserId;

  /// Sends [name] to both backends, each in its own try/catch so one
  /// failing never blocks the other.
  static Future<void> capture(
    String name, [
    Map<String, Object>? parameters,
  ]) async {
    try {
      await analytics.logEvent(name: name, parameters: parameters);
    } catch (_) {}
    try {
      await postHog.capture(eventName: name, properties: parameters);
    } catch (_) {}
  }

  /// Enables collection and sets up both backends (from AppBootstrap).
  static Future<void> init() async {
    try {
      await analytics.setAnalyticsCollectionEnabled(true);
    } catch (_) {}

    try {
      final config = PostHogConfig(AppConfig.postHogApiKey)
        ..host = AppConfig.postHogHost
        ..debug = AppConfig.isDev
        // App lifecycle events only; screen views are logged manually.
        ..captureApplicationLifecycleEvents = true
        // Person profiles only for identified users (visitors aren't billed).
        ..personProfiles = PostHogPersonProfiles.identifiedOnly;
      // Session Replay stays off on purpose (performance).
      await postHog.setup(config);
    } catch (_) {}
  }
}
