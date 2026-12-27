import 'dart:async';

import 'package:fwz/core/app/providers/leaderboard_provider.dart';
import 'package:fwz/data/models/leaderboard/leaderboard_model.dart';
import 'package:material_ui/material_ui.dart';

/// Total entries on the full page (podium + rows), padded with "TBD" rows.
const int kLeaderboardFullPageRowTarget = 20;

/// LeaderboardPage state over LeaderboardProvider: owns the socket room
/// watch, a 30s tick for "Updated Xm ago", and the padded display rows.
class LeaderboardViewModel extends ChangeNotifier {
  final LeaderboardProvider _provider;
  Timer? _tickTimer;

  LeaderboardViewModel({required LeaderboardProvider provider})
    : _provider = provider {
    _provider.addListener(_onProviderChanged);
    _provider.watch();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.load();
    });
    // Tick so "Updated Xm ago" advances between updates.
    _tickTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => notifyListeners(),
    );
  }

  void _onProviderChanged() => notifyListeners();

  @override
  void dispose() {
    _tickTimer?.cancel();
    _provider.removeListener(_onProviderChanged);
    _provider.unwatch();
    super.dispose();
  }

  // Provider passthrough
  bool get hasData => _provider.hasData;
  String? get error => _provider.error;
  List<LeaderboardEntryModel> get items => _provider.items;
  LeaderboardMeModel? get me => _provider.me;

  /// Last board refresh (REST or socket), for "Updated Xm ago".
  DateTime? get lastUpdatedAt => _provider.lastUpdatedAt;

  Future<void> load() => _provider.load();

  // Derived display state
  /// Padded to [kLeaderboardFullPageRowTarget] entries (never truncated); an
  /// empty board pads too, keeping the normal layout.
  List<LeaderboardEntryModel> get displayItems =>
      padLeaderboardEntries(items, kLeaderboardFullPageRowTarget);

  /// True when the user is ranked but not in the real [items] (padded rows
  /// carry ranks too); the page then pins a "You" card.
  bool get meNeedsPinnedCard {
    final m = me;
    if (m == null || !m.isRanked) return false;
    return !items.any((e) => e.rank == m.rank);
  }
}
