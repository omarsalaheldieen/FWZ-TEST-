import 'package:dio/dio.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/prize/redemption_model.dart';

/// The user's prize redemption: context, draft selection and reservation.
class RedemptionRepository {
  RedemptionRepository._();
  static final RedemptionRepository instance = RedemptionRepository._();

  final Dio _dio = DioClient.dio;

  // Cached reads (per account, CachePolicies.prizes): part of the prizes
  // snapshot, see PrizesProvider. Every write below drops them.
  static const _context = CachedResource<RedemptionContextModel>(
    policy: CachePolicies.prizes,
    parse: _parseContext,
  );
  static const _selection = CachedResource<RedemptionSelectionModel>(
    policy: CachePolicies.prizes,
    parse: _parseSelection,
  );
  static const _reservation = CachedResource<RedemptionReservationModel?>(
    policy: CachePolicies.prizes,
    parse: _parseReservation,
  );

  static RedemptionContextModel _parseContext(Map<String, dynamic> body) =>
      RedemptionContextModel.fromJson(body['data'] as Map<String, dynamic>);

  static RedemptionSelectionModel _parseSelection(Map<String, dynamic> body) {
    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) return const RedemptionSelectionModel.empty();
    return RedemptionSelectionModel.fromJson(data);
  }

  static RedemptionReservationModel? _parseReservation(
    Map<String, dynamic> body,
  ) {
    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) return null;
    return RedemptionReservationModel.fromJson(data);
  }

  static Map<String, dynamic> _query(String eventId) => {'eventId': eventId};

  /// Drops the saved redemption reads and the prize catalog (its per-user
  /// quantities change with them) of [eventId]; null: every event.
  static Future<void> forgetSaved({String? eventId}) async {
    final cache = ApiCache.instance;
    await Future.wait([
      cache.forgetPath(ApiEndpoints.prizes, eventId: eventId),
      cache.forgetPath(ApiEndpoints.redemptionContext, eventId: eventId),
      cache.forgetPath(ApiEndpoints.redemptionSelection, eventId: eventId),
      cache.forgetPath(ApiEndpoints.redemptionReservation, eventId: eventId),
    ]);
  }

  // Context
  /// GET /redemptions/me/context?eventId=
  Future<RedemptionContextModel> getContext({
    required String eventId,
    bool force = false,
  }) => _context.fetch(
    ApiEndpoints.redemptionContext,
    query: _query(eventId),
    force: force,
  );

  Future<Cached<RedemptionContextModel>?> peekContext({
    required String eventId,
  }) => _context.peek(ApiEndpoints.redemptionContext, query: _query(eventId));

  /// [peekContext] from memory only (no await).
  Cached<RedemptionContextModel>? peekContextSync({
    required String eventId,
  }) => _context.peekSync(ApiEndpoints.redemptionContext, query: _query(eventId));

  // Selection (draft basket)
  /// GET /redemptions/me/selection?eventId=
  Future<RedemptionSelectionModel> getSelection({
    required String eventId,
    bool force = false,
  }) => _selection.fetch(
    ApiEndpoints.redemptionSelection,
    query: _query(eventId),
    force: force,
  );

  Future<Cached<RedemptionSelectionModel>?> peekSelection({
    required String eventId,
  }) =>
      _selection.peek(ApiEndpoints.redemptionSelection, query: _query(eventId));

  /// [peekSelection] from memory only (no await).
  Cached<RedemptionSelectionModel>? peekSelectionSync({
    required String eventId,
  }) =>
      _selection.peekSync(ApiEndpoints.redemptionSelection, query: _query(eventId));

  /// PUT /redemptions/me/selection?eventId= — replaces the whole basket:
  /// pass the complete desired state, not a delta (an empty map clears it).
  Future<RedemptionSelectionModel> saveSelection(
    Map<String, int> quantityByPrizeId, {
    required String eventId,
  }) async {
    final response = await _dio.put(
      ApiEndpoints.redemptionSelection,
      queryParameters: {'eventId': eventId},
      data: RedemptionItemsRequest(
        quantityByPrizeId: quantityByPrizeId,
      ).toJson(),
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) return const RedemptionSelectionModel.empty();
    return RedemptionSelectionModel.fromJson(data);
  }

  // Reservation (confirmed request)
  /// GET /redemptions/me/reservation?eventId=: null when there is none;
  /// other errors throw.
  Future<RedemptionReservationModel?> getReservation({
    required String eventId,
    bool force = false,
  }) async {
    try {
      return await _reservation.fetch(
        ApiEndpoints.redemptionReservation,
        query: _query(eventId),
        force: force,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        // None on the server: a saved reservation must not come back.
        await ApiCache.instance.forgetPath(
          ApiEndpoints.redemptionReservation,
          eventId: eventId,
        );
        return null;
      }
      rethrow;
    }
  }

  /// The saved reservation read (its data may be null = none), or null
  /// when nothing is saved; never the network.
  Future<Cached<RedemptionReservationModel?>?> peekReservation({
    required String eventId,
  }) => _reservation.peek(
    ApiEndpoints.redemptionReservation,
    query: _query(eventId),
  );

  /// [peekReservation] from memory only (no await).
  Cached<RedemptionReservationModel?>? peekReservationSync({
    required String eventId,
  }) => _reservation.peekSync(
    ApiEndpoints.redemptionReservation,
    query: _query(eventId),
  );

  /// POST /redemptions/me/reservation?eventId= — confirms the current
  /// selection. No request body; the server reads the stored selection.
  Future<RedemptionReservationModel> confirmReservation({
    required String eventId,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.redemptionReservation,
      queryParameters: {'eventId': eventId},
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return RedemptionReservationModel.fromJson(data);
  }

  /// PUT /redemptions/me/reservation?eventId=: edits a confirmed reservation
  /// (full replace, `confirmed: true`).
  Future<RedemptionReservationModel> updateReservation(
    Map<String, int> quantityByPrizeId, {
    required String eventId,
  }) async {
    final response = await _dio.put(
      ApiEndpoints.redemptionReservation,
      queryParameters: {'eventId': eventId},
      data: RedemptionItemsRequest(
        quantityByPrizeId: quantityByPrizeId,
        confirmed: true,
      ).toJson(),
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return RedemptionReservationModel.fromJson(data);
  }

  /// DELETE /redemptions/me/reservation?confirmed=true&eventId=
  /// (`confirmed=true` is the server's double-confirm guard).
  Future<void> cancelReservation({required String eventId}) async {
    await _dio.delete(
      ApiEndpoints.redemptionReservation,
      queryParameters: {'confirmed': true, 'eventId': eventId},
    );
  }
}
