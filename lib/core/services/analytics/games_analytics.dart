import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class GamesAnalytics {
  GamesAnalytics._();

  static const String _gameOpened = 'game_opened';
  static const String _gameRunFinished = 'game_run_finished';

  /// User opened a game from its card. [game] is its folder name.
  static Future<void> logGameOpened({required String game}) =>
      AnalyticsDispatcher.capture(_gameOpened, <String, Object>{'game': game});

  /// A run ended and was counted.
  static Future<void> logGameRunFinished({
    required String game,
    required String mode,
    required int score,
    required double seconds,
  }) => AnalyticsDispatcher.capture(_gameRunFinished, <String, Object>{
    'game': game,
    'mode': mode,
    'score': score,
    'seconds': seconds,
  });
}
