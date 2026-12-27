import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class AuthAnalytics {
  AuthAnalytics._();

  static const String _logout = 'logout';
  static const String _login = 'login';
  static const String _signUp = 'sign_up';
  static const String _passwordReset = 'password_reset';
  static const String _passwordChanged = 'password_changed';
  static const String _accountDeleted = 'account_deleted';

  static const String _otpSent = 'otp_sent';
  static const String _otpVerified = 'otp_verified';
  static const String _otpFailed = 'otp_failed';
  static const String _otpResent = 'otp_resent';

  /// User successfully logged in.
  static Future<void> logLogin() async {
    try {
      await AnalyticsDispatcher.analytics.logLogin(loginMethod: 'email');
    } catch (_) {}
    try {
      await AnalyticsDispatcher.postHog.capture(
        eventName: _login,
        properties: <String, Object>{'login_method': 'email'},
      );
    } catch (_) {}
  }

  /// User completed registration.
  static Future<void> logSignUp() async {
    try {
      await AnalyticsDispatcher.analytics.logSignUp(signUpMethod: 'email');
    } catch (_) {}
    try {
      await AnalyticsDispatcher.postHog.capture(
        eventName: _signUp,
        properties: <String, Object>{'sign_up_method': 'email'},
      );
    } catch (_) {}
  }

  /// User signed out.
  static Future<void> logLogout() => AnalyticsDispatcher.capture(_logout);

  /// User successfully reset their password.
  static Future<void> logPasswordReset() =>
      AnalyticsDispatcher.capture(_passwordReset);

  /// User successfully changed their password from settings.
  static Future<void> logPasswordChanged() =>
      AnalyticsDispatcher.capture(_passwordChanged);

  /// User deleted their account. Must be called BEFORE signOut().
  static Future<void> logAccountDeleted() =>
      AnalyticsDispatcher.capture(_accountDeleted);

  static Future<void> logOtpSent({
    required String channel,
    required String otpContext,
  }) => AnalyticsDispatcher.capture(_otpSent, <String, Object>{
    'channel': channel,
    'otp_context': otpContext,
  });

  static Future<void> logOtpVerified({
    required String channel,
    required String otpContext,
  }) => AnalyticsDispatcher.capture(_otpVerified, <String, Object>{
    'channel': channel,
    'otp_context': otpContext,
  });

  static Future<void> logOtpFailed({
    required String channel,
    required String otpContext,
  }) => AnalyticsDispatcher.capture(_otpFailed, <String, Object>{
    'channel': channel,
    'otp_context': otpContext,
  });

  static Future<void> logOtpResent({
    required String channel,
    required String otpContext,
  }) => AnalyticsDispatcher.capture(_otpResent, <String, Object>{
    'channel': channel,
    'otp_context': otpContext,
  });
}
