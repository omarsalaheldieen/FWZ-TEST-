import 'package:dio/dio.dart';
import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/core/network/interceptors/request_throttle_interceptor.dart';
import 'package:fwz/data/models/participation/participation_model.dart';

class ParticipationRepository {
  ParticipationRepository._();
  static final ParticipationRepository instance = ParticipationRepository._();

  final Dio _dio = DioClient.dio;

  /// POST /participations — join [activationId]'s queue.
  Future<ParticipationModel> join(String activationId) async {
    final response = await _dio.post(
      ApiEndpoints.participations,
      data: {'activationId': activationId},
    );
    final data = response.data as Map<String, dynamic>;
    return ParticipationModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /participations/:id/leave — no data payload on success.
  Future<void> leave(String participationId) async {
    await _dio.post(ApiEndpoints.participationLeave(participationId));
  }

  // My Queues history, cached per account (CachePolicies.myQueues: shown
  // instantly, always refreshed). The live state uses getMyParticipations,
  // never the cache.
  static const _myQueues = CachedResource<List<ParticipationModel>>(
    policy: CachePolicies.myQueues,
    parse: _parseList,
  );

  static List<ParticipationModel> _parseList(Map<String, dynamic> body) {
    final list = body['data'] as List<dynamic>;
    return list
        .map((e) => ParticipationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /participations/me?eventId= for the My Queues history, through the
  /// cache.
  Future<List<ParticipationModel>> getMyQueues({
    required String eventId,
    bool force = false,
  }) => _myQueues.fetch(
    ApiEndpoints.myParticipations,
    query: {'eventId': eventId},
    force: force,
  );

  /// The saved My Queues history, or null; never the network.
  Future<Cached<List<ParticipationModel>>?> peekMyQueues({
    required String eventId,
  }) => _myQueues.peek(
    ApiEndpoints.myParticipations,
    query: {'eventId': eventId},
  );

  /// [peekMyQueues] from memory only (no await).
  Cached<List<ParticipationModel>>? peekMyQueuesSync({
    required String eventId,
  }) => _myQueues.peekSync(
    ApiEndpoints.myParticipations,
    query: {'eventId': eventId},
  );

  /// GET /participations/me?eventId=: the user's participations in that
  /// event. [live]: after a socket reconnect, always reaches the server.
  Future<List<ParticipationModel>> getMyParticipations({
    required String eventId,
    bool live = false,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.myParticipations,
      queryParameters: {'eventId': eventId},
      options: live
          ? Options(extra: {RequestThrottleInterceptor.bypass: true})
          : null,
    );
    final data = response.data as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>;
    return list
        .map((e) => ParticipationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
