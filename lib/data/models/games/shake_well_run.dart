import 'dart:convert';
import 'dart:math' as math;

/// Ways to play: `trial` ends after 1500 m, `daily` has low gravity.
enum RunMode { descent, daily, trial }

/// How a run ended.
enum RunEnd { crushed, finish }

/// Things on the course: half width and height in metres. A pop breaks the
/// soft ones.
enum ItemKind {
  can(0, 0),
  gate(0, 0),
  low(1.4, 1.05, soft: true),
  crate(1, 1.9, soft: true),
  ball(1.05, 2.1),
  blockA(1.15, 3),
  blockB(1.1, 3);

  const ItemKind(this.width, this.height, {this.soft = false});
  final double width, height;
  final bool soft;
}

class CourseItem {
  CourseItem(this.kind, this.s, this.x, this.y, {this.roll = 0, this.at = 0});
  final ItemKind kind;
  final double s, y;

  /// A ball rolls this far to both sides, starting at [at].
  final double roll, at;
  double x;
  bool done = false, gone = false;
}

class Ramp {
  const Ramp(this.a, this.b, this.x, this.w, this.h);
  final double a, b, x, w, h;
}

class Gap {
  const Gap(this.a, this.b);
  final double a, b;
}

/// Something to see or hear; `text` is the key of the words to show.
class RunEvent {
  const RunEvent(this.kind, this.text, this.points);
  final String kind, text;
  final int points;
}

/// What a finished run was worth.
class RunResult {
  const RunResult({
    required this.mode,
    required this.seed,
    required this.score,
    required this.metres,
    required this.seconds,
    required this.cans,
    required this.rolls,
    required this.dents,
    required this.bestPop,
    required this.finished,
    required this.record,
  });
  final RunMode mode;
  final int seed, score, metres, cans, rolls, dents, bestPop;
  final double seconds;
  final bool finished;

  /// Everything the player did, see [ShakeWellRun.replay].
  final String record;

  /// gold, silver or bronze for a fast trial, else null.
  String? get medal => mode != RunMode.trial || !finished
      ? null
      : seconds <= 46
      ? 'gold'
      : seconds <= 49
      ? 'silver'
      : seconds <= 53
      ? 'bronze'
      : null;

  factory RunResult.fromJson(Map<String, dynamic> json) => RunResult(
    mode: RunMode.values.byName(json['mode'] as String),
    seed: json['seed'] as int,
    score: json['score'] as int,
    metres: json['metres'] as int,
    seconds: (json['seconds'] as num).toDouble(),
    cans: json['cans'] as int,
    rolls: json['rolls'] as int,
    dents: json['dents'] as int,
    bestPop: json['bestPop'] as int,
    finished: json['finished'] as bool,
    record: json['record'] as String,
  );

  Map<String, dynamic> toJson() => {
    'rules': ShakeWellRun.version,
    'mode': mode.name,
    'seed': seed,
    'score': score,
    'metres': metres,
    'seconds': seconds,
    'cans': cans,
    'rolls': rolls,
    'dents': dents,
    'bestPop': bestPop,
    'finished': finished,
    'record': record,
  };
}

/// Rules of one SHAKE WELL run, no pictures. Same seed + same input = same
/// run on every phone and on a server, so [replay] can check a score.
class ShakeWellRun {
  ShakeWellRun(this.mode, this.seed)
    : _dice = seed & _bits32,
      length = mode == RunMode.trial ? 1500 : double.infinity,
      _gravity = mode == RunMode.daily ? 15 : 20 {
    _log.addAll([
      version,
      mode.index,
      for (var i = 0; i < 32; i += 8) (seed >> i) & 255,
    ]);
    _plan();
  }

  /// Goes up with every change that makes an old record play differently.
  static const version = 1;

  /// All runs are played in steps of this length, whatever the screen does.
  static const double stepTime = 1 / 120;

  static const _bits32 = 0xFFFFFFFF;

  /// Pressure in per cent -> multiplier.
  static const _multipliers = {100: 8, 80: 5, 60: 4, 40: 3, 20: 2};

  final RunMode mode;
  final int seed;
  final double length;
  final double _gravity;

  double distance = 0, x = 0, height = 0, speed = 0, xSpeed = 0;
  double heightSpeed = 0;

  /// Seconds since "Go", and seconds until it.
  double time = 0, countdown = 2.4;

  /// In per cent: over 100 the can bursts at 130.
  double pressure = 50;
  double score = 0;

  /// Seconds of boost left, and how long it was at first.
  double boost = 0, boostLength = 1;
  double _boostPressure = 0;

  /// Radians of the roll done and still to do.
  double rollAngle = 0, rollLeft = 0;
  double airTime = 0, safeFor = 0, crashFor = 0;
  double _lift = 0;
  int dents = 0, cans = 0, rolls = 0, bestPop = 0;
  int _rollsInAir = 0;
  bool onGround = true, gliding = false;
  RunEnd? end;

  final items = <CourseItem>[];
  final ramps = <Ramp>[];
  final gaps = <Gap>[];
  final events = <RunEvent>[];
  CourseItem? lastHit;

  double steering = 0;
  bool holding = false;

  int get multiplier {
    for (final MapEntry(:key, :value) in _multipliers.entries) {
      if (pressure >= key) return value;
    }
    return 1;
  }

  // Player input
  /// -1 is hard left, 1 is hard right.
  void steer(double value) {
    final code = (value.clamp(-1.0, 1.0) * 100).round() + 100;
    if (code != (steering * 100).round() + 100) _input(code);
  }

  /// A finger on the right: hops, and glides while it stays down.
  void press() => _input(201);
  void release() {
    if (holding) _input(202);
  }

  /// Rolls in the air.
  void flick({required bool toRight}) => _input(toRight ? 204 : 203);

  /// Opens the can: points and a boost for the pressure in it.
  void pop() => _input(205);

  void _input(int code) {
    if (end != null) return;
    var pause = _steps - _logged;
    _logged = _steps;
    for (; pause > 127; pause >>= 7) {
      _log.add(pause & 127 | 128);
    }
    _log
      ..add(pause)
      ..add(code);
    _apply(code);
  }

  void _apply(int code) {
    switch (code) {
      case 201:
        holding = true;
        if (onGround && countdown == 0) {
          heightSpeed = 8.4;
          onGround = false;
          airTime = 0;
          _rollsInAir = 0;
          _say('hop');
        }
      case 202:
        holding = false;
      case 203 || 204:
        if (!onGround && rollLeft == 0 && airTime > .06) {
          rollLeft = (code == 204 ? 2 : -2) * math.pi;
          _say('flick');
        }
      case 205:
        _pop();
      default:
        steering = (code - 100) / 100;
    }
  }

  void _pop() {
    if (boost > 0 || countdown > 0 || crashFor > 0) return;
    if (pressure < 33) return _say('flat', 'flat');
    final whole = pressure.round(), points = whole * 5 * multiplier;
    bestPop = math.max(bestPop, whole);
    score += points;
    _say('pop', pressure >= 100 ? 'redline' : 'pop', points);
    boost = boostLength = 1 + pressure / 100 * 2;
    _boostPressure = pressure;
  }

  // Time
  int _steps = 0;
  double _rest = 0;
  double _distance0 = 0, _x0 = 0, _height0 = 0, _roll0 = 0;

  /// Plays on in whole steps; the time left over only moves the picture
  /// ([viewDistance] …), so it is smooth at every refresh rate.
  void advance(double seconds) {
    _rest = math.min(_rest + seconds, .1);
    while (_rest >= stepTime) {
      _distance0 = distance;
      _x0 = x;
      _height0 = height;
      _roll0 = rollAngle;
      step();
      _rest -= stepTime;
    }
  }

  double _between(double from, double to) =>
      from + (to - from) * (_rest / stepTime);
  double get viewDistance => _between(_distance0, distance);
  double get viewX => _between(_x0, x);
  double get viewHeight => _between(_height0, height);
  double get viewRoll => rollAngle == 0 ? 0 : _between(_roll0, rollAngle);

  // Course
  int _dice;
  double _next = 60;
  int _pieces = 0;

  /// Mulberry32: the same dice on every phone.
  double _roll() {
    _dice = (_dice + 0x6D2B79F5) & _bits32;
    var t = _times(_dice ^ (_dice >>> 15), 1 | _dice);
    t = ((t + _times(t ^ (t >>> 7), 61 | t)) & _bits32) ^ t;
    return (t ^ (t >>> 14)) / 4294967296;
  }

  /// 32-bit product, also where a number only has 53 exact bits (JavaScript).
  static int _times(int a, int b) =>
      ((a & 0xFFFF) * b + ((((a >>> 16) * b) & 0xFFFF) << 16)) & _bits32;

  /// Lays the course as far as the eye can see.
  void _plan() {
    while (_next < distance + 760 && _next < length - 60) {
      _lay();
    }
  }

  /// The road runs straight and even around jumps.
  bool isLevel(double s) =>
      ramps.any((r) => s > r.a - 30 && s < r.b + 30) ||
      gaps.any((g) => s > g.a - 30 && s < g.b + 30);

  Gap? gapAt(double s) {
    for (final g in gaps) {
      if (s > g.a && s < g.b) return g;
    }
    return null;
  }

  double _floor(double s, double x) {
    for (final r in ramps) {
      if (s >= r.a && s <= r.b && (x - r.x).abs() < r.w + .6) {
        return (s - r.a) / (r.b - r.a) * r.h;
      }
    }
    return gapAt(s) != null ? -99 : 0;
  }

  /// The next stretch. The first six teach one thing each, then the dice decide.
  void _lay() {
    final s = _next, side = _roll() < .5 ? -1.0 : 1.0;
    void put(ItemKind kind, double d, double x, [double y = 0]) =>
        items.add(CourseItem(kind, s + d, x, y));
    void line(
      double d,
      double from,
      double to,
      int count, [
      double Function(double k)? y,
    ]) {
      for (var i = 0; i < count; i++) {
        final k = i / (count - 1);
        final across =
            from + (to - from) * (.5 - .5 * _sin(math.pi * (.5 - k)));
        put(ItemKind.can, d + i * 4.4, across, y == null ? .95 : y(k));
      }
    }

    void ramp(double d, double x, double w, double h) =>
        ramps.add(Ramp(s + d, s + d + 8, x, w, h));
    void ball(double d, double x) => items.add(
      CourseItem(ItemKind.ball, s + d, x, 0, roll: 3.4, at: _roll() * 6),
    );

    final piece = _pieces++;
    final double long;
    switch (piece < 6 ? piece : (_roll() * 8).floor()) {
      case 0:
        line(0, side * 3.6, -side * 3.6, 9);
        long = 58;
      case 1:
        put(ItemKind.low, 26, -1.5);
        put(ItemKind.low, 26, 1.5);
        line(12, 0, 0, 7, (k) => .95 + 2.1 * math.max(0, _sin(math.pi * k)));
        long = 62;
      case 2:
        ramp(8, side * 2, 2.6, 1.9);
        line(20, side * 2, 0, 6, (k) => 3.1 + 1.6 * _sin(math.pi * k));
        put(ItemKind.gate, 34, side, 3.6);
        long = 84;
      case 3:
        put(ItemKind.blockA, 8, side * 2.6);
        put(ItemKind.blockB, 32, -side * 2.6);
        put(ItemKind.blockA, 56, side * 3);
        line(4, -side * 3, -side * 2, 3);
        line(26, side * 2.6, side * 2.6, 3);
        line(50, -side * 2.4, -side * 2.4, 3);
        long = 76;
      case 4:
        for (final x in const [-4.6, -2.3, 0.0, 2.3, 4.6]) {
          if (x != side * 4.6) put(ItemKind.crate, 24, x);
        }
        line(4, 0, side * 4.6, 4);
        line(30, 0, 0, 5);
        long = 66;
      case 5:
        ramp(10, 0, 5.4, 1.9);
        gaps.add(Gap(s + 18, s + 50));
        line(22, 0, 0, 7, (k) => 3 + .9 * _sin(math.pi * k));
        long = 88;
      case 6:
        ball(30, side * 3);
        ball(58, -side * 3);
        line(8, 0, 0, 3);
        line(38, 0, 0, 4);
        long = 78;
      default:
        put(ItemKind.blockB, 20, 0);
        put(ItemKind.low, 20, side * 3.2);
        line(12, -side * 3.6, -side * 3.6, 5);
        long = 52;
    }
    _next += long + math.max(6.0, 26 - piece * 1.2);
  }

  // One step
  void _say(String kind, [String text = '', int points = 0]) =>
      events.add(RunEvent(kind, text, points));

  void _win(String kind, String text, int points) {
    score += points;
    _say(kind, text, points);
  }

  void _dent(String text) {
    if (safeFor > 0 || crashFor > 0) return;
    dents++;
    safeFor = 1.9;
    speed *= .4;
    rollLeft = rollAngle = 0;
    _say('dent', text);
    if (dents >= 3) crashFor = 1.1;
  }

  void step() {
    _steps++;
    if (end != null) {
      // Rolls to a stop.
      speed = _toward(speed, 0, 1.3);
      distance += speed * stepTime;
      height = math.max(0, height - 8 * stepTime);
      onGround = height == 0;
      xSpeed = _toward(xSpeed, 0, 6);
      return;
    }
    if (countdown == 0) time += stepTime;
    _plan();
    if (countdown > 0) {
      final first = countdown == 2.4, before = (countdown / .8).ceil();
      countdown = math.max(0, countdown - stepTime);
      final now = (countdown / .8).ceil();
      if (first || now != before) _say('count', now > 0 ? '$now' : 'go');
      return;
    }
    if (crashFor > 0) {
      crashFor = math.max(0, crashFor - stepTime);
      speed = _toward(speed, 0, 3);
      distance += speed * stepTime;
      height = math.max(0, height - 9 * stepTime);
      if (crashFor == 0) _finish(RunEnd.crushed);
      return;
    }
    safeFor = math.max(0, safeFor - stepTime);
    _drive();
    if (onGround) {
      _roll2ground();
    } else {
      _fly();
    }
    if (pressure >= 130) {
      pressure = 45;
      _dent('burst');
    }
    items.forEach(_meet);
    while (items.isNotEmpty && items.first.s < distance - 12) {
      items.removeAt(0);
    }
    while (ramps.isNotEmpty && ramps.first.b < distance - 14) {
      ramps.removeAt(0);
    }
    while (gaps.isNotEmpty && gaps.first.b < distance - 14) {
      gaps.removeAt(0);
    }
    if (distance >= length) _finish(RunEnd.finish);
  }

  void _drive() {
    if (boost > 0) {
      boost = math.max(0, boost - stepTime);
      pressure = math.max(
        0,
        pressure - _boostPressure / boostLength * stepTime,
      );
      if (boost == 0) _say('empty');
    }
    final top = 27.0 + math.min(10.0, distance / 240) + (boost > 0 ? 17 : 0);
    speed = _toward(speed, top, speed >= top ? 1.6 : (boost > 0 ? 3.4 : 1.5));
    distance += speed * stepTime;
    score += speed * stepTime * multiplier;
    xSpeed = _toward(xSpeed, steering * 13.5, onGround ? 9 : 5);
    x = (x + xSpeed * stepTime).clamp(-6.2, 6.2);
  }

  void _roll2ground() {
    final floor = _floor(distance, x);
    if (floor > height - .5) {
      _lift = floor > height ? (floor - height) / stepTime * .72 : 0;
      height = floor;
      heightSpeed = 0;
      return;
    }
    onGround = false;
    airTime = 0;
    _rollsInAir = 0;
    heightSpeed = math.max(heightSpeed, math.min(7.6, _lift));
    if (height > 1) _say('launch');
  }

  void _fly() {
    final floor = _floor(distance, x);
    airTime += stepTime;
    gliding =
        holding &&
        heightSpeed < 1.5 &&
        airTime > .22 &&
        rollLeft == 0 &&
        height > -.3;
    heightSpeed -= (gliding ? _gravity * .28 : _gravity) * stepTime;
    if (gliding) heightSpeed = math.max(heightSpeed, -2.5);
    height += heightSpeed * stepTime;
    if (rollLeft != 0) {
      final part = math.min(rollLeft.abs(), 11.6 * stepTime) * rollLeft.sign;
      rollLeft -= part;
      rollAngle += part;
      if (rollLeft.abs() < 1e-4) {
        rollLeft = rollAngle = 0;
        rolls++;
        _rollsInAir++;
        pressure += 7;
        _win('trick', _rollsInAir > 1 ? 'again' : 'roll', 300 * multiplier);
      }
    }
    final gap = gapAt(distance);
    if (gap != null && height < -3.2) {
      _dent('gap');
      distance = gap.b + 1;
      height = heightSpeed = 0;
      onGround = true;
      gliding = false;
    } else if (gap == null && height <= floor) {
      final hard = rollLeft.abs() > .9, clean = airTime > .9 || _rollsInAir > 0;
      height = floor;
      onGround = true;
      gliding = false;
      heightSpeed = _lift = rollLeft = rollAngle = 0;
      if (hard) return _dent('lid');
      _say('land', clean ? 'clean' : '');
      pressure += clean ? 10.0 : (airTime > .5 ? 3.0 : 0.0);
    }
  }

  void _meet(CourseItem o) {
    if (o.roll != 0 && !o.gone) o.x = _sin(time * .9 + o.at) * o.roll;
    final d = o.s - distance;
    if (o.done || d > 3) return;
    final dx = (o.x - x).abs(), kind = o.kind;
    if (kind == ItemKind.can) {
      if (d.abs() < 1.7 && dx < 1.5 && (o.y - height - .7).abs() < 1.6) {
        o.done = o.gone = true;
        cans++;
        pressure = math.min(pressure + 1.2, math.max(pressure, 112));
        score += 10 * multiplier;
        _say('can');
      }
    } else if (kind == ItemKind.gate) {
      if (d < 0) {
        o.done = true;
        if (dx < 3.1 && (o.y - height - 1).abs() < 2.9) {
          final points = 250 * multiplier;
          pressure += 6;
          _win('gate', 'gate', points);
        }
      }
    } else if (d.abs() < 1.5 && dx < kind.width + .72 && height < kind.height) {
      o.done = true;
      if (kind.soft) o.gone = true;
      if (kind.soft && boost > 0) {
        lastHit = o;
        _win('smash', 'smash', 150 * multiplier);
      } else if (safeFor <= 0) {
        lastHit = o;
        _dent(kind.soft ? 'soft' : 'rock');
      } else if (!kind.soft) {
        o.done = false;
      }
    } else if (d < -1.5) {
      o.done = true;
      if (!kind.soft && dx < kind.width + 1.75 && safeFor <= 0) {
        final points = 100 * multiplier;
        pressure += 4;
        _win('near', 'near', points);
      }
    }
  }

  // Result
  int _metres = 0;

  /// The can still rolls to a stop after this; that no longer counts.
  void _finish(RunEnd how) {
    end = how;
    _metres = math.min(distance, length).floor();
  }

  final _log = <int>[];
  int _logged = 0;

  /// Null until the run has ended.
  RunResult? get result => end == null
      ? null
      : RunResult(
          mode: mode,
          seed: seed,
          score: score.round(),
          metres: _metres,
          seconds: (time * 100).round() / 100,
          cans: cans,
          rolls: rolls,
          dents: dents,
          bestPop: bestPop,
          finished: end == RunEnd.finish,
          record: base64Url.encode(_log),
        );

  /// Plays a [RunResult.record] to its end. Throws a [FormatException] when it
  /// is damaged, from other rules or without an end.
  static ShakeWellRun replay(String record) {
    final log = base64Url.decode(record);
    if (log.length < 6 ||
        log[0] != version ||
        log[1] >= RunMode.values.length) {
      throw const FormatException('not a record of these rules');
    }
    var seed = 0;
    for (var i = 0; i < 4; i++) {
      seed += log[2 + i] * (1 << (8 * i));
    }
    final run = ShakeWellRun(RunMode.values[log[1]], seed);
    void play(int steps) {
      for (var i = 0; i < steps && run.end == null; i++) {
        run.step();
        run.events.clear();
        // Half an hour: nobody plays that long, but a forged record could.
        if (run._steps > 216000) throw const FormatException('no end');
      }
    }

    for (var i = 6; i < log.length; i++) {
      var pause = 0;
      for (var shift = 0; ; shift += 7) {
        final part = log[i++];
        pause += (part & 127) << shift;
        if (part < 128) break;
        if (shift > 14 || i >= log.length) {
          throw const FormatException('damaged');
        }
      }
      if (i >= log.length || log[i] > 205) {
        throw const FormatException('damaged');
      }
      play(pause);
      run._input(log[i]);
    }
    play(216001);
    return run;
  }
}

double _toward(double from, double to, double rate) =>
    to + (from - to) * _exp(-rate * ShakeWellRun.stepTime);

// Own exp and sin: the built-in ones differ in the last digit between phones.
double _exp(double x) {
  var part = 1.0, sum = 1.0;
  for (var i = 1; i < 12; i++) {
    part *= x / i;
    sum += part;
  }
  return sum;
}

double _sin(double x) {
  x -= (x / (2 * math.pi) + .5).floorToDouble() * 2 * math.pi;
  if (x.abs() > math.pi / 2) x = (x > 0 ? math.pi : -math.pi) - x;
  var part = x, sum = x;
  for (var i = 2; i < 20; i += 2) {
    part *= -x * x / (i * (i + 1));
    sum += part;
  }
  return sum;
}
