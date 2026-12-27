import 'package:dio/dio.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/prize/redemption_review_model.dart';

/// Staff desk: verify and fulfill an attendee's prize redemption.
class RedemptionReviewRepository {
  RedemptionReviewRepository._();
  static final RedemptionReviewRepository instance =
      RedemptionReviewRepository._();

  final Dio _dio = DioClient.dio;

  /// POST /redemptions/review — looks up the scanned attendee's pending
  /// redemption reservation (if any) for [eventId].
  Future<RedemptionReviewModel> review({
    required String qrCode,
    required String eventId,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.redemptionReview,
      data: {'qrCode': qrCode, 'eventId': eventId},
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return RedemptionReviewModel.fromJson(data);
  }

  /// POST /redemptions/confirm — fulfills [reservationId]; fails with
  /// prizeSelectionInvalid when it is no longer open.
  Future<RedemptionConfirmResultModel> confirm({
    required String reservationId,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.redemptionConfirm,
      data: {'reservationId': reservationId},
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return RedemptionConfirmResultModel.fromJson(data);
  }
}
