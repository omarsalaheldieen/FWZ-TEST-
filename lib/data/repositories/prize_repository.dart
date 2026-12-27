import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/data/models/prize/prize_model.dart';

class PrizeRepository {
  PrizeRepository._();
  static final PrizeRepository instance = PrizeRepository._();

  // Cached per account (`myQuantity` / `isEligible` are per user); part
  // of the prizes snapshot, see PrizesProvider.
  static const _prizes = CachedResource<List<PrizeModel>>(
    policy: CachePolicies.prizes,
    parse: _parse,
  );

  static List<PrizeModel> _parse(Map<String, dynamic> body) {
    final list = body['data'] as List<dynamic>;
    return list
        .map((e) => PrizeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Map<String, dynamic> _query(String? eventId) => {'eventId': ?eventId};

  /// GET /prizes?eventId=X — public catalog, inactive included (callers
  /// filter by isActive).
  Future<List<PrizeModel>> getPrizes({String? eventId, bool force = false}) =>
      _prizes.fetch(ApiEndpoints.prizes, query: _query(eventId), force: force);

  /// The saved copy, or null; never the network.
  Future<Cached<List<PrizeModel>>?> peekPrizes({String? eventId}) =>
      _prizes.peek(ApiEndpoints.prizes, query: _query(eventId));

  /// [peekPrizes] from memory only (no await).
  Cached<List<PrizeModel>>? peekPrizesSync({String? eventId}) =>
      _prizes.peekSync(ApiEndpoints.prizes, query: _query(eventId));
}
