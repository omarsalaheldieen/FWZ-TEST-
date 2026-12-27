import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/mixins/event_catalog_load.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/featured_game/featured_game_model.dart';
import 'package:fwz/data/repositories/featured_games_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Featured games of the selected event (`GET /featured-games?eventId=`,
/// public). Follows [EventScope].
class FeaturedGamesProvider extends ChangeNotifier
    with EventCatalogLoad<List<FeaturedGameModel>> {
  FeaturedGamesProvider._();
  static final FeaturedGamesProvider instance = FeaturedGamesProvider._();

  // Data
  List<FeaturedGameModel> _games = [];
  List<FeaturedGameModel> get games => List.unmodifiable(_games);

  final FeaturedGamesRepository _repo = FeaturedGamesRepository.instance;

  /// Event the games belong to (follows [EventScope]).
  String? _eventId;

  /// Called by EventScope when the selected event changes: drops the old
  /// event's games and refetches if the event page asked for them.
  void scopeToEvent(String eventId) {
    if (eventId == _eventId) return;
    _eventId = eventId;
    reset();
    if (isInUse) loadCatalog();
  }

  // Catalog load
  @override
  String get catalogTag => '[FeaturedGamesProvider]';

  // Never shown: the band hides when there are no games.
  @override
  String get catalogErrorMessage => appL10n().prizesGenericError;

  @override
  bool get keepsLoadedOnFailure => false;

  @override
  String? resolveCatalogEventId() {
    final eventId = _eventId ?? EventScope.requestEventId;
    _eventId ??= eventId;
    return eventId;
  }

  @override
  Future<Cached<List<FeaturedGameModel>>?> peekCatalog(String eventId) =>
      _repo.peekFeaturedGames(eventId: eventId);

  @override
  Cached<List<FeaturedGameModel>>? peekCatalogSync(String eventId) =>
      _repo.peekFeaturedGamesSync(eventId: eventId);

  @override
  Future<List<FeaturedGameModel>> fetchCatalog(
    String eventId, {
    required bool force,
  }) => _repo.getFeaturedGames(eventId: eventId, force: force);

  @override
  void applyCatalog(List<FeaturedGameModel> data) => _games = data;

  @override
  void clearCatalog() => _games = [];
}
