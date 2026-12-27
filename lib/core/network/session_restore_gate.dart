import 'dart:async';

/// Holds API requests while the stored session is being validated at launch,
/// so no second refresh can rotate the refresh token away mid-check.
abstract final class SessionRestoreGate {
  static Completer<void>? _check;

  /// True when no session check is in flight.
  static bool get isOpen => _check == null;

  static void begin() => _check ??= Completer<void>();

  static void end() {
    final check = _check;
    _check = null;
    if (check != null && !check.isCompleted) check.complete();
  }

  /// Completes when the check ends, or after [timeout] so a request never
  /// hangs on a stuck check.
  static Future<void> wait({Duration timeout = const Duration(seconds: 60)}) {
    final check = _check;
    if (check == null) return Future<void>.value();
    return check.future.timeout(timeout, onTimeout: () {});
  }
}
