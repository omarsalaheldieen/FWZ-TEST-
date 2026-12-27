import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class QuestsAnalytics {
  QuestsAnalytics._();

  static const String _questOpened = 'quest_opened';
  static const String _questScanOpened = 'quest_scan_opened';
  static const String _questScanSuccess = 'quest_scan_success';
  static const String _questScanFailed = 'quest_scan_failed';
  static const String _questClaimed = 'quest_claimed';

  /// User opened a quest's description sheet. [questId] — stable, no PII.
  static Future<void> logQuestOpened({required String questId}) =>
      AnalyticsDispatcher.capture(_questOpened, <String, Object>{
        'quest_id': questId,
      });

  /// User opened the quest QR scan camera screen.
  static Future<void> logQuestScanOpened() =>
      AnalyticsDispatcher.capture(_questScanOpened);

  /// A scanned quest QR was successfully processed (POST
  /// /quests/:id/scan). [questId] — stable, no PII.
  static Future<void> logQuestScanSuccess({required String questId}) =>
      AnalyticsDispatcher.capture(_questScanSuccess, <String, Object>{
        'quest_id': questId,
      });

  /// A quest scan attempt failed. [reason] is the AppError code (e.g.
  /// "QUEST_QR_MISMATCH") or "unknown" — no PII.
  static Future<void> logQuestScanFailed({required String reason}) =>
      AnalyticsDispatcher.capture(_questScanFailed, <String, Object>{
        'reason': reason,
      });

  /// User claimed a completed quest's points (POST /quests/:id/claim).
  /// [questId] — stable, no PII. [score] — points credited.
  static Future<void> logQuestClaimed({
    required String questId,
    required int score,
  }) => AnalyticsDispatcher.capture(_questClaimed, <String, Object>{
    'quest_id': questId,
    'score': score,
  });
}
