import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class ActivationsAnalytics {
  ActivationsAnalytics._();

  static const String _activationJoined = 'activation_joined';
  static const String _activationLeft = 'activation_left';

  /// User successfully joined an activation's queue (POST /participations).
  /// [activationId] — stable, no PII.
  static Future<void> logActivationJoined({required String activationId}) =>
      AnalyticsDispatcher.capture(_activationJoined, <String, Object>{
        'activation_id': activationId,
      });

  /// User successfully left an activation's queue
  /// (POST /participations/:id/leave). [activationId] — stable, no PII.
  static Future<void> logActivationLeft({required String activationId}) =>
      AnalyticsDispatcher.capture(_activationLeft, <String, Object>{
        'activation_id': activationId,
      });
}
