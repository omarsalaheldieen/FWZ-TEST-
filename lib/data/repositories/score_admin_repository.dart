import 'package:dio/dio.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/score/score_admin_result_model.dart';
import 'package:fwz/data/models/score/score_admin_user_list_model.dart';

/// Score Admin staff desk: look up a user's score and adjust it.
class ScoreAdminRepository {
  ScoreAdminRepository._();
  static final ScoreAdminRepository instance = ScoreAdminRepository._();

  final Dio _dio = DioClient.dio;

  /// POST /scores/scan — by scanned [qrCode] or picked [username] (exactly
  /// one is expected) within the staff-selected [eventId].
  Future<ScoreAdjustResultModel> scan({
    required String eventId,
    String? qrCode,
    String? username,
  }) async {
    assert(
      (qrCode != null && qrCode.trim().isNotEmpty) ||
          (username != null && username.trim().isNotEmpty),
      'scan() needs a non-empty qrCode or username',
    );
    final response = await _dio.post(
      ApiEndpoints.scoresScan,
      data: {
        'eventId': eventId,
        if (qrCode != null && qrCode.trim().isNotEmpty) 'qrCode': qrCode.trim(),
        if (username != null && username.trim().isNotEmpty)
          'username': username.trim(),
      },
    );
    final data = response.data as Map<String, dynamic>;
    return ScoreAdjustResultModel.fromJson(
      data['data'] as Map<String, dynamic>,
    );
  }

  /// GET /users — paginated user directory for the picker; [search] is
  /// omitted when blank.
  Future<ScoreAdminUsersPageModel> fetchUsers({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.users,
      queryParameters: {
        'page': page,
        'limit': limit,
        'sortBy': 'createdAt',
        'sortOrder': 'desc',
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    return ScoreAdminUsersPageModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  /// POST /scores/adjust — [userId] comes from the preceding [scan]
  /// response; [eventId] is the staff-selected event the scan used.
  Future<ScoreAdjustResultModel> adjust({
    required String userId,
    required String eventId,
    required ScoreAdjustOperation operation,
    required int amount,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.scoresAdjust,
      data: {
        'userId': userId,
        'eventId': eventId,
        'operation': operation.apiValue,
        'amount': amount,
      },
    );
    final data = response.data as Map<String, dynamic>;
    return ScoreAdjustResultModel.fromJson(
      data['data'] as Map<String, dynamic>,
    );
  }
}
