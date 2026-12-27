import 'dart:async';

import 'package:fwz/core/app/providers/my_queues_provider.dart';
import 'package:fwz/data/models/participation/participation_model.dart';
import 'package:material_ui/material_ui.dart';

/// My Queues state over the cached MyQueuesProvider: groups participations
/// into active, in queue and history (LEFT hidden); Leave removes locally.
class MyQueuesViewModel extends ChangeNotifier {
  final MyQueuesProvider _provider;

  MyQueuesViewModel({MyQueuesProvider? provider})
    : _provider = provider ?? MyQueuesProvider.instance {
    _provider.addListener(_onProviderChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _provider.load());
    // 1s tick keeps the queued cards' elapsed time live (only while open).
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      notifyListeners();
    });
  }

  void _onProviderChanged() => notifyListeners();

  Timer? _ticker;

  // Provider passthrough
  bool get isLoading =>
      _provider.isLoading || (!_provider.hasData && !_provider.hasError);
  bool get hasError => _provider.hasError;

  // Checks the visible buckets, not _provider.all: LEFT-only accounts
  // would otherwise skip the empty state.
  bool get isEmpty =>
      !isLoading &&
      !hasError &&
      active.isEmpty &&
      inQueue.isEmpty &&
      history.isEmpty;

  /// PLAYING right now — usually 0 or 1, but not enforced client-side.
  List<ParticipationModel> get active => _provider.all
      .where((p) => p.status == ParticipationStatus.playing)
      .toList();

  /// QUEUED or WAITING_AREA — every activation this account is currently
  /// waiting on, possibly several at once.
  List<ParticipationModel> get inQueue => _provider.all
      .where(
        (p) =>
            p.status == ParticipationStatus.queued ||
            p.status == ParticipationStatus.waitingArea,
      )
      .toList();

  /// Visible terminal participations (LEFT excluded), newest first by
  /// resolvedAt, else joinedAt.
  List<ParticipationModel> get history {
    final terminal = _provider.all
        .where(
          (p) =>
              ParticipationStatus.isTerminal(p.status) &&
              p.status != ParticipationStatus.left,
        )
        .toList();
    terminal.sort((a, b) {
      final aDate = a.resolvedAt ?? a.joinedAt ?? DateTime(0);
      final bDate = b.resolvedAt ?? b.joinedAt ?? DateTime(0);
      return bDate.compareTo(aDate);
    });
    return terminal;
  }

  /// Error retry and pull-to-refresh; the only refetch from this page.
  Future<void> reload() => _provider.refresh();

  /// After a successful Leave: removes the entry locally, no refetch.
  void onParticipationLeft(String activationId) =>
      _provider.removeLocally(activationId);

  /// Elapsed time since [from] as "0m 00s", recomputed every tick.
  String elapsedSince(DateTime? from) {
    if (from == null) return '0m 00s';
    final elapsed = DateTime.now().difference(from);
    final minutes = elapsed.inMinutes.clamp(0, 99);
    final seconds = elapsed.inSeconds.remainder(60).clamp(0, 59);
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderChanged);
    _ticker?.cancel();
    super.dispose();
  }
}
