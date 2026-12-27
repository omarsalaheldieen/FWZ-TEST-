enum AppEnvironment { dev, prod }

class AppConfig {
  static late final AppEnvironment environment;

  /// Initialize once at app startup
  static void init(AppEnvironment env) {
    environment = env;
  }

  // Helpers
  static bool get isDev => environment == AppEnvironment.dev;
  static bool get isProd => environment == AppEnvironment.prod;

  /// Base domain (without /api)
  static String get base {
    switch (environment) {
      case AppEnvironment.dev:
        return 'https://api.glesports.dev';
      case AppEnvironment.prod:
        return 'https://api.fwzesports.com';
    }
  }

  /// API path
  static const String apiPath = '/api';

  /// Full API URL
  static String get baseUrl => '$base$apiPath';

  /// PostHog project key; client-safe (it can only write events).
  /// Dev uses the prod key until a separate dev project exists.
  static String get postHogApiKey {
    switch (environment) {
      case AppEnvironment.dev:
        return 'phc_rEdpnwEYZRnbcddCc4VGWA2d7rcWrr6vyv4yFSPcTzdN';
      case AppEnvironment.prod:
        return 'phc_rEdpnwEYZRnbcddCc4VGWA2d7rcWrr6vyv4yFSPcTzdN';
    }
  }

  /// PostHog Cloud US ingestion host.
  static const String postHogHost = 'https://us.i.posthog.com';

  /// Network timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
