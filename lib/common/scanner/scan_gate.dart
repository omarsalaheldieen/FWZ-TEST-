/// Spaces camera scans: one at a time, a pause after each result, and the
/// last code again only after it has left the view for [sameCodeGap].
class ScanGate {
  ScanGate({
    this.cooldown = const Duration(milliseconds: 1500),
    this.sameCodeGap = const Duration(seconds: 2),
  });

  final Duration cooldown;
  final Duration sameCodeGap;

  bool _isBusy = false;
  String? _lastCode;
  DateTime? _lastSeenAt;
  DateTime? _resumeAt;

  /// True if [code] may be sent now; busy until [finish].
  bool tryStart(String code) {
    final now = DateTime.now();

    if (code == _lastCode) {
      final lastSeen = _lastSeenAt;
      _lastSeenAt = now;
      if (lastSeen != null && now.difference(lastSeen) < sameCodeGap) {
        return false;
      }
    }

    if (_isBusy) return false;
    final resumeAt = _resumeAt;
    if (resumeAt != null && now.isBefore(resumeAt)) return false;

    _isBusy = true;
    _lastCode = code;
    _lastSeenAt = now;
    return true;
  }

  /// Ends the scan and starts the [cooldown].
  void finish() {
    final now = DateTime.now();
    _isBusy = false;
    _resumeAt = now.add(cooldown);
    if (_lastCode != null) _lastSeenAt = now;
  }

  /// Lets the last code be sent again.
  void forgetLastCode() {
    _lastCode = null;
    _lastSeenAt = null;
  }
}
