import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class CodePushAnalytics {
  CodePushAnalytics._();

  static const String _downloaded = 'code_push_downloaded';
  static const String _failed = 'code_push_failed';
  static const String _promptShown = 'code_push_prompt_shown';
  static const String _restartTapped = 'code_push_restart_tapped';

  /// Patch fully downloaded; [downloadMs] is null when found already staged.
  static Future<void> logDownloaded({
    required int patchNumber,
    required String track,
    int? downloadMs,
  }) => AnalyticsDispatcher.capture(_downloaded, <String, Object>{
    'patch_number': patchNumber,
    'track': track,
    'download_ms': ?downloadMs,
  });

  /// [stage] is 'check' or 'download'.
  static Future<void> logFailed({
    required String stage,
    required String reason,
    required String track,
  }) => AnalyticsDispatcher.capture(_failed, <String, Object>{
    'stage': stage,
    'reason': reason,
    'track': track,
  });

  static Future<void> logPromptShown({
    required int patchNumber,
    required bool critical,
  }) => AnalyticsDispatcher.capture(_promptShown, <String, Object>{
    'patch_number': patchNumber,
    'critical': critical ? 1 : 0,
  });

  static Future<void> logRestartTapped({required int patchNumber}) =>
      AnalyticsDispatcher.capture(_restartTapped, <String, Object>{
        'patch_number': patchNumber,
      });
}
