import 'package:dio/dio.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/feature_scan/feature_scan_result_model.dart';
import 'package:fwz/data/models/feature_scan/ticket_feature_definition_model.dart';

class FeatureScanRepository {
  FeatureScanRepository._();
  static final FeatureScanRepository instance = FeatureScanRepository._();

  final Dio _dio = DioClient.dio;

  /// GET /ticket-features?eventId=X&isActive=true
  Future<List<TicketFeatureDefinitionModel>> getTicketFeatures({
    required String eventId,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.ticketFeatures,
      queryParameters: {'eventId': eventId, 'isActive': true},
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as List<dynamic>;
    return data
        .map(
          (e) =>
              TicketFeatureDefinitionModel.fromJson(e as Map<String, dynamic>),
        )
        .toList();
  }

  /// POST /feature-scans; scan outcomes arrive as HTTP 200 in `data`. The
  /// server picks the event day itself.
  Future<FeatureScanResultModel> scan({
    required String qrCode,
    required String featureId,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.featureScans,
      data: {'qrCode': qrCode, 'featureId': featureId},
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return FeatureScanResultModel.fromJson(data);
  }
}
