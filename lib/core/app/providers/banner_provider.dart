import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/mixins/event_catalog_load.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/banner/banner_model.dart';
import 'package:fwz/data/repositories/banner_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Promotional banners of the selected event (`GET /banners?eventId=`,
/// public). Follows [EventScope].
class BannerProvider extends ChangeNotifier
    with EventCatalogLoad<List<BannerModel>> {
  BannerProvider._();
  static final BannerProvider instance = BannerProvider._();

  // Data
  List<BannerModel> _banners = [];
  List<BannerModel> get banners => List.unmodifiable(_banners);

  final BannerRepository _repo = BannerRepository.instance;

  /// Event the banners belong to (follows [EventScope]).
  String? _eventId;

  /// Called by EventScope when the selected event changes: drops the old
  /// event's banners and refetches if the event page asked for them.
  void scopeToEvent(String eventId) {
    if (eventId == _eventId) return;
    _eventId = eventId;
    reset();
    if (isInUse) loadCatalog();
  }

  // Catalog load
  @override
  String get catalogTag => '[BannerProvider]';

  // Fail-open: the carousel shows the event banner alone
  @override
  String get catalogErrorMessage => appL10n().bannersLoadError;

  @override
  bool get keepsLoadedOnFailure => false;

  @override
  String? resolveCatalogEventId() {
    final eventId = _eventId ?? EventScope.requestEventId;
    _eventId ??= eventId;
    return eventId;
  }

  @override
  Future<Cached<List<BannerModel>>?> peekCatalog(String eventId) =>
      _repo.peekBanners(eventId: eventId);

  @override
  Cached<List<BannerModel>>? peekCatalogSync(String eventId) =>
      _repo.peekBannersSync(eventId: eventId);

  @override
  Future<List<BannerModel>> fetchCatalog(
    String eventId, {
    required bool force,
  }) => _repo.getBanners(eventId: eventId, force: force);

  @override
  void applyCatalog(List<BannerModel> data) => _banners = data;

  @override
  void clearCatalog() => _banners = [];
}
