import 'package:dio/dio.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_entry_model.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_pool_model.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_result_model.dart';

class RaffleDrawRepository {
  RaffleDrawRepository._();
  static final RaffleDrawRepository instance = RaffleDrawRepository._();

  final Dio _dio = DioClient.dio;

  /// GET /raffle-draws/pool?raffleId=X[&q=search] — `q` is omitted (not
  /// sent empty) when [query] is blank.
  Future<RaffleDrawPoolModel> getPool(String raffleId, {String? query}) async {
    final response = await _dio.get(
      ApiEndpoints.raffleDrawPool,
      queryParameters: {
        'raffleId': raffleId,
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      },
    );
    final data = response.data as Map<String, dynamic>;
    return RaffleDrawPoolModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// GET /raffle-draws/cards: paginated drawn cards of [eventId], across
  /// every raffle when [raffleId] is null.
  Future<RaffleDrawCardsPageModel> getCards({
    required String eventId,
    String? raffleId,
    int page = 1,
    int limit = 20,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
    String? status,
    String? eventDayId,
    String? include,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.raffleDrawCards,
      queryParameters: {
        'eventId': eventId,
        'page': page,
        'limit': limit,
        'sortBy': sortBy,
        'sortOrder': sortOrder,
        'raffleId': ?raffleId,
        if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
        if (eventDayId != null && eventDayId.trim().isNotEmpty)
          'eventDayId': eventDayId.trim(),
        if (include != null && include.trim().isNotEmpty)
          'include': include.trim(),
      },
    );
    return RaffleDrawCardsPageModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  /// POST /raffle-draws?eventId=: random draw of [count] winners. eventId is
  /// a query param because the body DTO rejects it.
  Future<RaffleDrawResultModel> drawRandom({
    required String eventId,
    required String raffleId,
    required int count,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.raffleDraws,
      queryParameters: {'eventId': eventId},
      data: {'raffleId': raffleId, 'count': count},
    );
    final data = response.data as Map<String, dynamic>;
    return RaffleDrawResultModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /raffle-draws/manual — draw one specific pool member.
  Future<RaffleDrawResultModel> drawManual({
    required String raffleId,
    required String userId,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.raffleDrawManual,
      data: {'raffleId': raffleId, 'userId': userId},
    );
    final data = response.data as Map<String, dynamic>;
    return RaffleDrawResultModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /raffle-draws/scan — verify a winner's ticket QR at the desk.
  Future<RaffleDrawEntryModel> scanVerify({
    required String raffleId,
    required String qrCode,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.raffleDrawScan,
      data: {'raffleId': raffleId, 'qrCode': qrCode},
    );
    final data = response.data as Map<String, dynamic>;
    return RaffleDrawEntryModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /raffle-draws/entries/:id/resolve — finalize WON/LOST; [status] is
  /// the raw request string ("WON"/"LOST").
  Future<RaffleDrawEntryModel> resolveEntry(
    String entryId, {
    required String status,
    String? note,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.raffleDrawResolve(entryId),
      data: {
        'status': status,
        if (note != null && note.isNotEmpty) 'note': note,
      },
    );
    final data = response.data as Map<String, dynamic>;
    return RaffleDrawEntryModel.fromJson(data['data'] as Map<String, dynamic>);
  }
}
