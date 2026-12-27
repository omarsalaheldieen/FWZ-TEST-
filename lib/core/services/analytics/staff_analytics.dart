import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class StaffAnalytics {
  StaffAnalytics._();

  static const String _staffActionSelected = 'staff_action_selected';
  static const String _scanOpened = 'scan_opened';
  static const String _scanSuccess = 'scan_success';
  static const String _scanFailed = 'scan_failed';
  static const String _featureScanOpened = 'feature_scan_opened';
  static const String _featureScanSuccess = 'feature_scan_success';
  static const String _featureScanFailed = 'feature_scan_failed';

  /// A staff action was tapped; [action] is its permission key.
  static Future<void> logStaffActionSelected({required String action}) =>
      AnalyticsDispatcher.capture(_staffActionSelected, <String, Object>{
        'action': action,
      });

  /// Staff user opened the ticket scan camera screen.
  static Future<void> logScanOpened() =>
      AnalyticsDispatcher.capture(_scanOpened);

  /// A scanned ticket was successfully checked in.
  static Future<void> logScanSuccess() =>
      AnalyticsDispatcher.capture(_scanSuccess);

  /// A scan attempt failed. [reason] is the AppError code (e.g.
  /// "ENTRY_TICKET_ALREADY_SCANNED") or "unknown" — no PII.
  static Future<void> logScanFailed({required String reason}) =>
      AnalyticsDispatcher.capture(_scanFailed, <String, Object>{
        'reason': reason,
      });

  /// Staff user opened the feature scan camera screen.
  static Future<void> logFeatureScanOpened() =>
      AnalyticsDispatcher.capture(_featureScanOpened);

  /// A scanned attendee QR was successfully processed against a ticket
  /// feature.
  static Future<void> logFeatureScanSuccess() =>
      AnalyticsDispatcher.capture(_featureScanSuccess);

  /// A feature scan attempt failed. [reason] is the reasonCode (e.g.
  /// "NOT_ENTERED") or "unknown"/"request_error" — no PII.
  static Future<void> logFeatureScanFailed({required String reason}) =>
      AnalyticsDispatcher.capture(_featureScanFailed, <String, Object>{
        'reason': reason,
      });
}
