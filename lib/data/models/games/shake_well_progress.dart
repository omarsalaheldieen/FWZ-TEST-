import 'package:fwz/data/models/games/shake_well_run.dart';

/// What a player reached in SHAKE WELL, and their last choices.
class ShakeWellProgress {
  const ShakeWellProgress({
    this.best = const {},
    this.runs = 0,
    this.cans = 0,
    this.can = 'original',
    this.mode = RunMode.descent,
    this.sound = true,
  });

  factory ShakeWellProgress.fromJson(Map<String, dynamic> json) {
    final best = json['best'] as Map<String, dynamic>;
    return ShakeWellProgress(
      best: {
        for (final MapEntry(:key, :value) in best.entries)
          RunMode.values.byName(key): RunResult.fromJson(
            value as Map<String, dynamic>,
          ),
      },
      runs: json['runs'] as int,
      cans: json['cans'] as int,
      can: json['can'] as String,
      mode: RunMode.values.byName(json['mode'] as String),
      sound: json['sound'] as bool,
    );
  }

  /// Best run of each mode, with its record: a server can check it later.
  final Map<RunMode, RunResult> best;

  /// All finished runs, and all cans collected in them.
  final int runs;
  final int cans;

  final String can;
  final RunMode mode;
  final bool sound;

  /// A trial counts by time and only when finished, the others by score. The
  /// daily best starts again with every new course.
  bool isBest(RunResult run) {
    final old = best[run.mode];
    return switch (run.mode) {
      RunMode.descent => old == null || run.score > old.score,
      RunMode.daily => run.seed != old?.seed || run.score > old!.score,
      RunMode.trial =>
        run.finished && (old == null || run.seconds < old.seconds),
    };
  }

  ShakeWellProgress withRun(RunResult run) => ShakeWellProgress(
    best: isBest(run) ? {...best, run.mode: run} : best,
    runs: runs + 1,
    cans: cans + run.cans,
    can: can,
    mode: mode,
    sound: sound,
  );

  ShakeWellProgress copyWith({String? can, RunMode? mode, bool? sound}) =>
      ShakeWellProgress(
        best: best,
        runs: runs,
        cans: cans,
        can: can ?? this.can,
        mode: mode ?? this.mode,
        sound: sound ?? this.sound,
      );

  Map<String, dynamic> toJson() => {
    'best': {
      for (final MapEntry(:key, :value) in best.entries)
        key.name: value.toJson(),
    },
    'runs': runs,
    'cans': cans,
    'can': can,
    'mode': mode.name,
    'sound': sound,
  };
}
