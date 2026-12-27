import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/data/models/score/score_model.dart';

class ScoreRepository {
  ScoreRepository._();
  static final ScoreRepository instance = ScoreRepository._();

  // Cached per account (CachePolicies.myScore: shown instantly, always
  // refreshed). Socket score.updated drops the saved copy.
  static const _score = CachedResource<ScoreModel>(
    policy: CachePolicies.myScore,
    parse: _parse,
  );

  static ScoreModel _parse(Map<String, dynamic> body) =>
      ScoreModel.fromJson(body['data'] as Map<String, dynamic>);

  static Map<String, dynamic> _query(String? eventId) => {'eventId': ?eventId};

  /// GET /scores/me?eventId=: the user's points and rank. [live]: after a
  /// socket reconnect, skips both 10 s floors.
  Future<ScoreModel> getMyScore({String? eventId, bool live = false}) =>
      _score.fetch(ApiEndpoints.scoresMe, query: _query(eventId), live: live);

  /// The saved copy for the signed-in account, or null; never the network.
  Future<Cached<ScoreModel>?> peekMyScore({String? eventId}) =>
      _score.peek(ApiEndpoints.scoresMe, query: _query(eventId));

  /// [peekMyScore] from memory only (no await).
  Cached<ScoreModel>? peekMyScoreSync({String? eventId}) =>
      _score.peekSync(ApiEndpoints.scoresMe, query: _query(eventId));
}
