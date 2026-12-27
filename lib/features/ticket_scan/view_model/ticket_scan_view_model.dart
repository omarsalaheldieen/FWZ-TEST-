import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:fwz/data/models/entry_scan/entry_scan_result_model.dart';
import 'package:fwz/data/repositories/entry_scan_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Either a business result (success or a reasonCode, both HTTP 200) or
/// a genuine request failure.
class ScanFeedback {
  final EntryScanResultModel? result;
  final bool isRequestError;

  /// Mapped AppError message (e.g. EVENT_NOT_ACTIVE); null for other
  /// failures, where the sheet shows scanReasonRequestError.
  final String? message;

  const ScanFeedback.result(EntryScanResultModel this.result)
    : isRequestError = false,
      message = null;

  const ScanFeedback.requestError({this.message})
    : result = null,
      isRequestError = true;

  bool get isSuccess => result?.isSuccessful ?? false;
}

/// Entry scan submission and result state for the staff member's selected
/// event (the server resolves the event day from the ticket).
class TicketScanViewModel extends ChangeNotifier {
  final EntryScanRepository _repository = EntryScanRepository.instance;

  /// The event every scan is checked against (StaffEventProvider).
  final String eventId;

  TicketScanViewModel({required this.eventId})
    : _checkpointLabel = AppStorage.getStaffCheckpointLabel();

  /// Gate this device scans at (e.g. "Gate A - South"); kept per device.
  String? _checkpointLabel;
  String? get checkpointLabel => _checkpointLabel;

  Future<void> setCheckpointLabel(String? label) async {
    final value = label?.trim();
    _checkpointLabel = (value == null || value.isEmpty) ? null : value;
    notifyListeners();
    await AppStorage.setStaffCheckpointLabel(_checkpointLabel);
  }

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  ScanFeedback? _feedback;
  ScanFeedback? get feedback => _feedback;

  /// True while the result sheet is up; new submissions are ignored.
  bool get isShowingFeedback => _feedback != null;

  void logScanOpened() => AnalyticsService.logScanOpened();

  /// Submits a scanned code; ignored while a request or result is pending.
  Future<void> submit(String qrCode, BuildContext context) async {
    if (_isSubmitting || isShowingFeedback) return;
    if (qrCode.trim().isEmpty) return;

    _isSubmitting = true;
    notifyListeners();

    try {
      final result = await _repository.checkIn(
        eventId: eventId,
        qrCode: qrCode.trim(),
        checkpointLabel: _checkpointLabel,
      );
      _feedback = ScanFeedback.result(result);
      if (result.isSuccessful) {
        AnalyticsService.logScanSuccess();
      } else {
        AnalyticsService.logScanFailed(reason: result.reasonCode ?? 'unknown');
      }
    } on DioException catch (e) {
      // Any AppError gets its mapped message; other failures get the generic
      // request error
      final inner = e.error;
      if (inner is AppError && context.mounted) {
        _feedback = ScanFeedback.requestError(
          message: AppErrorMapper.map(inner, context),
        );
        AnalyticsService.logScanFailed(reason: inner.code);
      } else {
        _feedback = const ScanFeedback.requestError();
        AnalyticsService.logScanFailed(reason: 'request_error');
      }
    } catch (_) {
      _feedback = const ScanFeedback.requestError();
      AnalyticsService.logScanFailed(reason: 'request_error');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Clears the result after the sheet closes so scanning resumes.
  void resetForNextScan() {
    _feedback = null;
    notifyListeners();
  }
}
