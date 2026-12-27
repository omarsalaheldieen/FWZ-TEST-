import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class RafflesAnalytics {
  RafflesAnalytics._();

  static const String _raffleApplied = 'raffle_applied';
  static const String _raffleScanOpened = 'raffle_scan_opened';
  static const String _raffleScanSuccess = 'raffle_scan_success';
  static const String _raffleScanFailed = 'raffle_scan_failed';

  /// User entered a raffle by tapping Apply (POST /raffles/:id/apply).
  /// [raffleId] — stable, no PII.
  static Future<void> logRaffleApplied({required String raffleId}) =>
      AnalyticsDispatcher.capture(_raffleApplied, <String, Object>{
        'raffle_id': raffleId,
      });

  /// User opened the raffle QR scan camera screen.
  static Future<void> logRaffleScanOpened() =>
      AnalyticsDispatcher.capture(_raffleScanOpened);

  /// A scanned raffle-stand QR was successfully applied
  /// (POST /raffles/scan). [raffleId] — stable, no PII.
  static Future<void> logRaffleScanSuccess({required String raffleId}) =>
      AnalyticsDispatcher.capture(_raffleScanSuccess, <String, Object>{
        'raffle_id': raffleId,
      });

  /// A raffle scan attempt failed. [reason] is the AppError code (e.g.
  /// "RAFFLE_QR_INVALID") or "unknown" — no PII.
  static Future<void> logRaffleScanFailed({required String reason}) =>
      AnalyticsDispatcher.capture(_raffleScanFailed, <String, Object>{
        'reason': reason,
      });
}
