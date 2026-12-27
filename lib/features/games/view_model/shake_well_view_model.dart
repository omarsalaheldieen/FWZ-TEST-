import 'dart:async';

import 'package:fwz/core/services/analytics/games_analytics.dart';
import 'package:fwz/core/services/games/game_screen.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/data/models/games/shake_well_progress.dart';
import 'package:fwz/data/models/games/shake_well_run.dart';
import 'package:fwz/data/repositories/games_repository.dart';
import 'package:fwz/features/games/model/shake_well_texts.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Opens SHAKE WELL and answers its page: hands out the courses, counts
/// every run from its record and saves the result.
class ShakeWellViewModel extends ChangeNotifier {
  static const _game = 'shake_well';

  /// Read on every use: another account has other results.
  ShakeWellProgress get _saved => GamesRepository.instance.shakeWell;

  /// The course of the run being played; only this one is counted.
  ({RunMode mode, int seed})? _course;

  int? get bestScore => _saved.best[RunMode.descent]?.score;

  Future<void> play(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    unawaited(GamesAnalytics.logGameOpened(game: _game));
    try {
      await GameScreen.open(
        GoRouter.of(context),
        'games/$_game',
        onMessage: (message) => _onMessage(message, l10n),
      );
    } catch (e, st) {
      AppLogger().error('[ShakeWellViewModel] open failed', e, st);
    }
  }

  @override
  void dispose() {
    unawaited(GameScreen.close());
    super.dispose();
  }

  void _onMessage(Map<String, dynamic> message, AppLocalizations l10n) {
    switch (message['type']) {
      case 'ready':
        _start(message['rules'] as int, l10n);
      case 'begin':
        final mode = RunMode.values.byName(message['mode'] as String);
        final seed = _seed(mode);
        _course = (mode: mode, seed: seed);
        _send({'type': 'course', 'mode': mode.name, 'seed': seed});
      case 'run':
        _count(message['record'] as String);
      case 'set':
        final mode = message['mode'] as String?;
        _save(
          _saved.copyWith(
            can: message['can'] as String?,
            mode: mode == null ? null : RunMode.values.byName(mode),
            sound: message['sound'] as bool?,
          ),
        );
    }
  }

  void _start(int rules, AppLocalizations l10n) {
    // A code push changes the rules here, but not in the page.
    if (rules != ShakeWellRun.version) {
      AppLogger().error('[ShakeWellViewModel] page has rules $rules');
      unawaited(GameScreen.close());
      return;
    }
    final saved = _saved;
    _send({
      'type': 'start',
      'lang': l10n.localeName,
      'texts': shakeWellTexts(l10n),
      'cans': shakeWellCans(l10n),
      'modes': shakeWellModes(l10n),
      'can': saved.can,
      'mode': saved.mode.name,
      'sound': saved.sound,
      'best': _best(saved),
    });
  }

  void _count(String record) {
    final run = ShakeWellRun.replay(record).result!;
    if (_course != (mode: run.mode, seed: run.seed)) {
      AppLogger().warning('[ShakeWellViewModel] run of an unknown course');
      return;
    }
    _course = null;
    final saved = _saved;
    final after = saved.withRun(run);
    _save(after);
    _send({
      'type': 'result',
      'run': run.toJson(),
      'medal': run.medal,
      'isBest': saved.isBest(run),
      'best': _best(after),
    });
    unawaited(
      GamesAnalytics.logGameRunFinished(
        game: _game,
        mode: run.mode.name,
        score: run.score,
        seconds: run.seconds,
      ),
    );
  }

  /// Everybody gets the same daily course, and always the same trial.
  int _seed(RunMode mode) {
    final now = DateTime.now();
    return switch (mode) {
      RunMode.descent => now.millisecondsSinceEpoch % 1000000,
      RunMode.daily => now.year * 372 + (now.month - 1) * 31 + now.day,
      RunMode.trial => 25,
    };
  }

  /// What the page shows as best: points, or seconds for a trial.
  Map<String, num> _best(ShakeWellProgress progress) => {
    for (final run in progress.best.values)
      if (run.mode != RunMode.daily || run.seed == _seed(RunMode.daily))
        run.mode.name: run.mode == RunMode.trial ? run.seconds : run.score,
  };

  void _send(Map<String, dynamic> message) =>
      unawaited(GameScreen.send(message));

  void _save(ShakeWellProgress progress) {
    unawaited(GamesRepository.instance.saveShakeWell(progress));
    // The card may be gone while its game still reports a run.
    if (hasListeners) notifyListeners();
  }
}
