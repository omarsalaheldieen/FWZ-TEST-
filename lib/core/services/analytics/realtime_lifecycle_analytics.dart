import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class RealtimeLifecycleAnalytics {
  RealtimeLifecycleAnalytics._();

  static const String _socketConnected = 'socket_connected';
  static const String _socketDisconnected = 'socket_disconnected';
  static const String _appBackgrounded = 'app_backgrounded';
  static const String _appResumed = 'app_resumed';

  /// The app's socket.io connection (re)connected.
  static Future<void> logSocketConnected() =>
      AnalyticsDispatcher.capture(_socketConnected);

  /// The socket disconnected; [reason] is socket.io's reason string.
  static Future<void> logSocketDisconnected({required String reason}) =>
      AnalyticsDispatcher.capture(_socketDisconnected, <String, Object>{
        'reason': reason,
      });

  /// App went to the background (any auth state).
  static Future<void> logAppBackgrounded() =>
      AnalyticsDispatcher.capture(_appBackgrounded);

  /// App returned to the foreground (any auth state).
  static Future<void> logAppResumed() =>
      AnalyticsDispatcher.capture(_appResumed);
}
