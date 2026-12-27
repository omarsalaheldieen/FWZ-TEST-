import 'dart:async';

import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/mixins/event_catalog_load.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/app_review/app_review_service.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';
import 'package:fwz/data/repositories/raffle_repository.dart';
import 'package:material_ui/material_ui.dart';

class RafflesProvider extends ChangeNotifier
    with EventCatalogLoad<List<RaffleModel>> {
  RafflesProvider._();
  static final RafflesProvider instance = RafflesProvider._();

  // Data
  final List<RaffleModel> _raffles = [];

  /// Everything the endpoint returned (diagnostics); UI uses [raffles].
  List<RaffleModel> get allRaffles => List.unmodifiable(_raffles);

  /// Visible raffles, including inactive ones (rendered dimmed).
  List<RaffleModel> get raffles =>
      List.unmodifiable(_raffles.where((r) => r.isListable));

  /// Visible and active only (the home teaser).
  List<RaffleModel> get activeRaffles =>
      List.unmodifiable(raffles.where((r) => r.isActive));

  /// Entered raffles (the "My Raffles" tab), filtered from the same list.
  List<RaffleModel> get myRaffles =>
      List.unmodifiable(raffles.where((r) => r.hasEntered));

  /// Not-yet-entered raffles (the All tab and the home teaser).
  List<RaffleModel> get availableRaffles =>
      List.unmodifiable(raffles.where((r) => !r.hasEntered));

  /// Open raffles per the server's `isOpen` (never computed from dates).
  List<RaffleModel> get openRaffles =>
      List.unmodifiable(raffles.where((r) => r.isOpen));

  final RaffleRepository _repo = RaffleRepository.instance;

  /// Not cached: the detail adds `announcement`, which the list lacks.
  Future<RaffleModel> fetchDetail(String id) => _repo.getRaffleById(id);

  // Entering
  /// POST /raffles/:id/apply. Returns the updated raffle; rethrows.
  Future<RaffleModel> apply(String id) async {
    final updated = await _repo.applyToRaffle(id);
    _upsert(updated);
    _dropSavedList(updated.eventId);
    unawaited(AnalyticsService.logRaffleApplied(raffleId: id));
    unawaited(AppReviewService.maybeRequestReview());
    return updated;
  }

  /// POST /raffles/scan with the raw QR [code]. Rethrows like [apply].
  Future<RaffleModel> scan(String code) async {
    final updated = await _repo.scanRaffle(code);
    _upsert(updated);
    _dropSavedList(updated.eventId);
    unawaited(AnalyticsService.logRaffleScanSuccess(raffleId: updated.id));
    unawaited(AppReviewService.maybeRequestReview());
    return updated;
  }

  /// `raffle.drawn`: drops the saved list and the 10 s floor, then refetches.
  /// The payload names no event: every event's saved list is dropped
  /// (the draw may belong to an event that is not selected).
  Future<void> refreshAfterDraw() async {
    await ApiCache.instance.invalidatePath(ApiEndpoints.raffles);
    return loadCatalog(force: true);
  }

  /// Entry state changed on the server: drop that event's saved list only.
  void _dropSavedList(String eventId) => unawaited(
    ApiCache.instance.invalidatePath(
      ApiEndpoints.raffles,
      eventId: EventScope.eventOr(eventId),
    ),
  );

  /// Applies the raffle returned by apply/scan; unknown ids are appended.
  void _upsert(RaffleModel updated) {
    final index = _raffles.indexWhere((r) => r.id == updated.id);
    if (index >= 0) {
      _raffles[index] = updated;
    } else {
      _raffles.add(updated);
    }
    notifyListeners();
  }

  // Catalog load
  @override
  String get catalogTag => '[RafflesProvider]';

  @override
  String get catalogErrorMessage => appL10n().rafflesLoadError;

  @override
  Future<Cached<List<RaffleModel>>?> peekCatalog(String eventId) =>
      _repo.peekRaffles(eventId: eventId);

  @override
  Cached<List<RaffleModel>>? peekCatalogSync(String eventId) =>
      _repo.peekRafflesSync(eventId: eventId);

  @override
  Future<List<RaffleModel>> fetchCatalog(
    String eventId, {
    required bool force,
  }) => _repo.getRaffles(eventId: eventId, force: force);

  @override
  void applyCatalog(List<RaffleModel> data) => _raffles
    ..clear()
    ..addAll(data);

  @override
  void clearCatalog() => _raffles.clear();
}
