import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/data/models/leaderboard/leaderboard_model.dart';

class LeaderboardRepository {
  LeaderboardRepository._();
  static final LeaderboardRepository instance = LeaderboardRepository._();

  // Cached per account (`me` is the signed-in user's rank;
  // CachePolicies.leaderboard: shown instantly, always refreshed). Socket
  // leaderboard.updated drops the saved copy.
  static const _board = CachedResource<LeaderboardModel>(
    policy: CachePolicies.leaderboard,
    parse: _parse,
  );

  static LeaderboardModel _parse(Map<String, dynamic> body) =>
      LeaderboardModel.fromJson(body['data'] as Map<String, dynamic>);

  static Map<String, dynamic> _query(String? eventId) => {'eventId': ?eventId};

  /// GET /scores/leaderboard?eventId= (`me` only when signed in). [force]:
  /// 10 s floor applies. [live]: after a socket reconnect, no floor.
  Future<LeaderboardModel> getLeaderboard({
    String? eventId,
    bool force = false,
    bool live = false,
  }) => _board.fetch(
    ApiEndpoints.scoresLeaderboard,
    query: _query(eventId),
    force: force,
    live: live,
  );

  /// The saved board for the signed-in account (or guest), or null; never
  /// the network.
  Future<Cached<LeaderboardModel>?> peekLeaderboard({String? eventId}) =>
      _board.peek(ApiEndpoints.scoresLeaderboard, query: _query(eventId));

  /// [peekLeaderboard] from memory only (no await).
  Cached<LeaderboardModel>? peekLeaderboardSync({String? eventId}) =>
      _board.peekSync(ApiEndpoints.scoresLeaderboard, query: _query(eventId));
}
