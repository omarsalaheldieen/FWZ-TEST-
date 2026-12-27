import 'package:dio/dio.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/activation/activation_roster_model.dart';
import 'package:fwz/data/models/activation/assigned_activation_model.dart';
import 'package:fwz/data/models/participation/participation_model.dart';

/// Staff "Activation Admin" flow: call the next player, start play, record
/// the result, and moderate participants.
class ActivationOperateRepository {
  ActivationOperateRepository._();
  static final ActivationOperateRepository instance =
      ActivationOperateRepository._();

  final Dio _dio = DioClient.dio;

  /// GET /activations/assigned — the activations this staff account is
  /// assigned to operate.
  Future<List<AssignedActivationModel>> getAssignedActivations() async {
    final response = await _dio.get(ApiEndpoints.assignedActivations);
    final data = response.data as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>;
    return list
        .map((e) => AssignedActivationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /activations/:id/participations — the current WAITING_AREA +
  /// PLAYING roster, with participant identity.
  Future<ActivationRosterModel> getParticipations(String activationId) async {
    final response = await _dio.get(
      ApiEndpoints.activationParticipations(activationId),
    );
    final data = response.data as Map<String, dynamic>;
    return ActivationRosterModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /activations/:id/participations/next — calls the next queued
  /// participant into WAITING_AREA.
  Future<ParticipationModel> callNext(String activationId) async {
    final response = await _dio.post(
      ApiEndpoints.activationParticipationsNext(activationId),
    );
    final data = response.data as Map<String, dynamic>;
    return ParticipationModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /participations/:id/play — moves a WAITING_AREA participant
  /// into PLAYING.
  Future<ParticipationModel> markPlaying(String participationId) async {
    final response = await _dio.post(
      ApiEndpoints.participationPlay(participationId),
    );
    final data = response.data as Map<String, dynamic>;
    return ParticipationModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /participations/:id/result — records the outcome; [result] is a
  /// ParticipationResult constant (WIN/LOSE/DRAW).
  Future<ParticipationModel> submitResult(
    String participationId,
    String result,
  ) async {
    final response = await _dio.post(
      ApiEndpoints.participationResult(participationId),
      data: {'result': result},
    );
    final data = response.data as Map<String, dynamic>;
    return ParticipationModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /participations/:id/cancel — cancels a WAITING_AREA
  /// participant. Success has no `data` payload.
  Future<void> cancel(String participationId) async {
    await _dio.post(ApiEndpoints.participationCancel(participationId));
  }

  /// POST /participations/:id/report — reports a participant. [reason] is a
  /// ParticipationReportReason constant; [details] may be empty.
  Future<void> report(
    String participationId, {
    required String reason,
    String details = '',
  }) async {
    await _dio.post(
      ApiEndpoints.participationReport(participationId),
      data: {'reason': reason, 'details': details},
    );
  }

  /// POST /participations/:id/remove — removes a participant entirely.
  /// Success has no `data` payload.
  Future<void> remove(String participationId) async {
    await _dio.post(ApiEndpoints.participationRemove(participationId));
  }
}
