import 'package:dio/dio.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/entry_scan/entry_scan_result_model.dart';

class EntryScanRepository {
  EntryScanRepository._();
  static final EntryScanRepository instance = EntryScanRepository._();

  final Dio _dio = DioClient.dio;

  /// POST /entry-scans. Scan outcomes arrive as HTTP 200 in `data`; only
  /// request failures throw.
  Future<EntryScanResultModel> checkIn({
    required String eventId,
    required String qrCode,
    String? checkpointLabel,
  }) async {
    final label = checkpointLabel?.trim();
    final response = await _dio.post(
      ApiEndpoints.entryScanCheckIn,
      data: {
        'eventId': eventId,
        'qrCode': qrCode,
        if (label != null && label.isNotEmpty) 'checkpointLabel': label,
      },
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return EntryScanResultModel.fromJson(data);
  }
}
