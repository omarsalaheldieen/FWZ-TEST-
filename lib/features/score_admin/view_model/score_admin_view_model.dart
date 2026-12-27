import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/data/models/score/score_admin_result_model.dart';
import 'package:fwz/data/repositories/score_admin_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Score Admin: one scan by QR code or username, then add or deduct
/// points, both scoped to the staff [eventId].
class ScoreAdminViewModel extends ChangeNotifier {
  final ScoreAdminRepository _repository = ScoreAdminRepository.instance;

  /// The staff-selected event (StaffEventProvider); the page rebuilds this
  /// view model when it changes.
  final String eventId;

  ScoreAdminViewModel({required this.eventId});

  bool _isScanning = false;
  bool get isScanning => _isScanning;

  /// A result or error is showing; new scans pause meanwhile.
  bool get isShowingResult => _result != null || _scanError != null;

  ScoreAdjustResultModel? _result;
  ScoreAdjustResultModel? get result => _result;

  /// A scan request failure, mapped by AppErrorMapper at the call site.
  AppError? _scanError;
  AppError? get scanError => _scanError;

  bool _isAdjusting = false;
  bool get isAdjusting => _isAdjusting;

  /// An adjust succeeded this scan; the sheet then hides its input and
  /// buttons.
  bool _hasAdjusted = false;
  bool get hasAdjusted => _hasAdjusted;

  void logScanOpened() => AnalyticsService.logStaffActionSelected(
    action: 'score_admin_scan_opened',
  );

  /// Submits a scanned [qrCode] or a picked [username] (exactly one); the
  /// server resolves the user and their score within [eventId].
  Future<void> submitScan({String? qrCode, String? username}) async {
    if (_isScanning || isShowingResult) return;
    final trimmedQr = qrCode?.trim();
    final trimmedUsername = username?.trim();
    final hasQr = trimmedQr != null && trimmedQr.isNotEmpty;
    final hasUsername = trimmedUsername != null && trimmedUsername.isNotEmpty;
    if (!hasQr && !hasUsername) return;

    _isScanning = true;
    notifyListeners();

    try {
      final result = await _repository.scan(
        eventId: eventId,
        qrCode: hasQr ? trimmedQr : null,
        username: hasUsername ? trimmedUsername : null,
      );
      _result = result;
    } on DioException catch (e) {
      _scanError = e.error is AppError
          ? e.error as AppError
          : AppError(code: AppErrorCode.unknown);
    } catch (e, st) {
      AppLogger().error('[ScoreAdminViewModel] scan failed', e, st);
      _scanError = AppError(code: AppErrorCode.unknown);
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  /// From the confirm sheet's Yes: on success [result] takes the server's
  /// new score and [hasAdjusted] flips; failures rethrow for the sheet.
  Future<void> submitAdjust(ScoreAdjustOperation operation, int amount) async {
    final current = _result;
    if (current == null || _isAdjusting) return;

    _isAdjusting = true;
    notifyListeners();

    try {
      final updated = await _repository.adjust(
        userId: current.userId,
        eventId: eventId,
        operation: operation,
        amount: amount,
      );
      _result = updated;
      _hasAdjusted = true;
      AnalyticsService.logStaffActionSelected(action: 'score_admin_adjusted');
    } finally {
      _isAdjusting = false;
      notifyListeners();
    }
  }

  /// Clears everything after the result or error sheet closes.
  void resetForNextScan() {
    _result = null;
    _scanError = null;
    _hasAdjusted = false;
    notifyListeners();
  }
}
