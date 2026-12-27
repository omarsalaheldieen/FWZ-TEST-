import 'dart:async';

import 'package:flutter/foundation.dart';

/// OTP countdown and resend limit (5 per hour) for ChangeNotifier
/// ViewModels. Call [disposeOtpTimer] from dispose().
mixin OtpTimerMixin on ChangeNotifier {
  Timer? _otpTimer;
  int _remainingSeconds = 0;
  int _resendCount = 0;
  final List<DateTime> _resendTimestamps = [];

  bool get timerActive => _remainingSeconds > 0;

  bool get canResend {
    if (_remainingSeconds > 0) return false;
    _pruneOldTimestamps();
    return _resendTimestamps.length < 5;
  }

  bool get resendLimitReached {
    _pruneOldTimestamps();
    return _resendTimestamps.length >= 5;
  }

  String get formattedTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  int get nextCooldown => 60 * (_resendCount + 1);

  void startOtpTimer(int seconds) {
    _remainingSeconds = seconds;
    _otpTimer?.cancel();
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        t.cancel();
        onOtpTimerExpired();
        notifyListeners();
      }
    });
    notifyListeners();
  }

  /// Records a resend attempt — increments count and timestamps list.
  void recordResend() {
    _resendTimestamps.add(DateTime.now());
    _resendCount++;
  }

  /// Override to react to timer reaching zero (e.g. clear persisted cooldown).
  void onOtpTimerExpired() {}

  void _pruneOldTimestamps() {
    final cutoff = DateTime.now().subtract(const Duration(hours: 1));
    _resendTimestamps.removeWhere((t) => t.isBefore(cutoff));
  }

  void disposeOtpTimer() {
    _otpTimer?.cancel();
  }
}
