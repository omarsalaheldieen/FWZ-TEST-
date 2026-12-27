import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/data/models/banner/banner_model.dart';

class BannerRepository {
  BannerRepository._();
  static final BannerRepository instance = BannerRepository._();

  // Cached (CachePolicies.banners: 10 min without a request).
  static const _banners = CachedResource<List<BannerModel>>(
    policy: CachePolicies.banners,
    parse: _parse,
  );

  static List<BannerModel> _parse(Map<String, dynamic> body) {
    final list = body['data'] as List<dynamic>;
    return list
        .map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Map<String, dynamic> _query(String? eventId) => {'eventId': ?eventId};

  /// GET /banners: the global banners, or [eventId]'s carousel slides.
  /// Cached inside its fresh window unless [force].
  Future<List<BannerModel>> getBanners({String? eventId, bool force = false}) =>
      _banners.fetch(
        ApiEndpoints.banners,
        query: _query(eventId),
        force: force,
      );

  /// The saved copy, or null; never the network.
  Future<Cached<List<BannerModel>>?> peekBanners({String? eventId}) =>
      _banners.peek(ApiEndpoints.banners, query: _query(eventId));

  /// [peekBanners] from memory only (no await).
  Cached<List<BannerModel>>? peekBannersSync({String? eventId}) =>
      _banners.peekSync(ApiEndpoints.banners, query: _query(eventId));
}
