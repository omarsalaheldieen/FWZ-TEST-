import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/data/models/featured_game/featured_game_model.dart';

class FeaturedGamesRepository {
  FeaturedGamesRepository._();
  static final FeaturedGamesRepository instance = FeaturedGamesRepository._();

  // Cached (CachePolicies.featuredGames: 10 min without a request).
  static const _games = CachedResource<List<FeaturedGameModel>>(
    policy: CachePolicies.featuredGames,
    parse: _parse,
  );

  // `data` may be null; malformed items and games without an image are
  // skipped so one bad entry never hides the band.
  static List<FeaturedGameModel> _parse(Map<String, dynamic> body) {
    final list = body['data'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(FeaturedGameModel.fromJson)
        .where((g) => g.id.isNotEmpty && g.image.isNotEmpty)
        .toList();
  }

  static Map<String, dynamic> _query(String eventId) => {'eventId': eventId};

  /// GET /featured-games?eventId=: the event's games, cached inside its
  /// fresh window unless [force].
  Future<List<FeaturedGameModel>> getFeaturedGames({
    required String eventId,
    bool force = false,
  }) => _games.fetch(
    ApiEndpoints.featuredGames,
    query: _query(eventId),
    force: force,
  );

  /// The saved copy, or null; never the network.
  Future<Cached<List<FeaturedGameModel>>?> peekFeaturedGames({
    required String eventId,
  }) => _games.peek(ApiEndpoints.featuredGames, query: _query(eventId));

  /// [peekFeaturedGames] from memory only (no await).
  Cached<List<FeaturedGameModel>>? peekFeaturedGamesSync({
    required String eventId,
  }) => _games.peekSync(ApiEndpoints.featuredGames, query: _query(eventId));
}
