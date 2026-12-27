import 'package:dio/dio.dart';
import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';

class RaffleRepository {
  RaffleRepository._();
  static final RaffleRepository instance = RaffleRepository._();

  final Dio _dio = DioClient.dio;

  // Cached per account (CachePolicies.raffles: shown instantly, always
  // refreshed). Apply / scan invalidate it.
  static const _raffles = CachedResource<List<RaffleModel>>(
    policy: CachePolicies.raffles,
    parse: _parse,
  );

  static List<RaffleModel> _parse(Map<String, dynamic> body) {
    final list = body['data'] as List<dynamic>;
    return list
        .map((e) => RaffleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Map<String, dynamic> _query(String? eventId) => {'eventId': ?eventId};

  /// GET /raffles?eventId=X: public catalog with per-user state when signed
  /// in. Not paged (server limit 100).
  Future<List<RaffleModel>> getRaffles({String? eventId, bool force = false}) =>
      _raffles.fetch(
        ApiEndpoints.raffles,
        query: _query(eventId),
        force: force,
      );

  /// The saved copy for the signed-in account, or null; never the network.
  Future<Cached<List<RaffleModel>>?> peekRaffles({String? eventId}) =>
      _raffles.peek(ApiEndpoints.raffles, query: _query(eventId));

  /// [peekRaffles] from memory only (no await).
  Cached<List<RaffleModel>>? peekRafflesSync({String? eventId}) =>
      _raffles.peekSync(ApiEndpoints.raffles, query: _query(eventId));

  /// GET /raffles/:id — single raffle. Same shape as a list item plus
  /// `announcement` (shape unconfirmed — see RaffleModel.announcement).
  Future<RaffleModel> getRaffleById(String id) async {
    final response = await _dio.get(ApiEndpoints.raffleById(id));
    final data = response.data as Map<String, dynamic>;
    return RaffleModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /raffles/:id/apply — tap-to-enter; returns the full updated raffle
  /// (`myState: "APPLIED"`), so no refetch is needed.
  Future<RaffleModel> applyToRaffle(String id) async {
    final response = await _dio.post(ApiEndpoints.raffleApply(id));
    final data = response.data as Map<String, dynamic>;
    return RaffleModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /raffles/scan — enter by scanning the raffle's QR; the raw value
  /// is sent as `qrCode`. Returns the updated raffle.
  Future<RaffleModel> scanRaffle(String code) async {
    final response = await _dio.post(
      ApiEndpoints.raffleScan,
      data: {'qrCode': code},
    );
    final data = response.data as Map<String, dynamic>;
    return RaffleModel.fromJson(data['data'] as Map<String, dynamic>);
  }
}
