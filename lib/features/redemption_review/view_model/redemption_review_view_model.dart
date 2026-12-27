import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/data/models/prize/redemption_review_model.dart';
import 'package:fwz/data/repositories/redemption_review_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Distinguishes WHY the confirm sheet isn't showing after a successful
/// review call — the page needs different copy for each.
enum RedemptionReviewOutcome {
  /// A PENDING reservation was found — show the itemized confirm sheet.
  pendingReservation,

  /// Review succeeded but the attendee has no confirmed reservation to
  /// fulfill yet (they haven't finished the in-app request flow).
  noPendingReservation,

  /// Review succeeded but the attendee isn't eligible to redeem at all
  /// right now (eligibility.canRedeem == false).
  ineligible,
}

/// Staff redemption desk: submitReview, then confirmReservation (a closed
/// reservation surfaces [confirmInvalidStatus]).
class RedemptionReviewViewModel extends ChangeNotifier {
  final RedemptionReviewRepository _repository =
      RedemptionReviewRepository.instance;

  final String eventId;

  RedemptionReviewViewModel({required this.eventId});

  bool _isReviewing = false;
  bool get isReviewing => _isReviewing;

  /// True while a review result is shown; the caller pauses re-submission
  /// meanwhile.
  bool get isShowingResult => _review != null || _reviewError != null;

  RedemptionReviewModel? _review;
  RedemptionReviewModel? get review => _review;

  RedemptionReviewOutcome? get outcome {
    final r = _review;
    if (r == null) return null;
    if (r.hasPendingReservation) {
      return RedemptionReviewOutcome.pendingReservation;
    }
    if (!r.eligibility.canRedeem) return RedemptionReviewOutcome.ineligible;
    return RedemptionReviewOutcome.noPendingReservation;
  }

  /// Set on a review request failure, mapped with AppErrorMapper at the
  /// call site.
  AppError? _reviewError;
  AppError? get reviewError => _reviewError;

  bool _isConfirming = false;
  bool get isConfirming => _isConfirming;

  RedemptionConfirmResultModel? _confirmResult;
  RedemptionConfirmResultModel? get confirmResult => _confirmResult;

  /// The server's details.status when confirm fails with
  /// prizeSelectionInvalid; null otherwise (other errors rethrow).
  String? _confirmInvalidStatus;
  String? get confirmInvalidStatus => _confirmInvalidStatus;

  void logScanOpened() => AnalyticsService.logStaffActionSelected(
    action: 'redemption_review_scan_opened',
  );

  /// Submits a scanned attendee QR code for review against [eventId].
  Future<void> submitReview(String qrCode) async {
    if (_isReviewing || isShowingResult) return;
    if (qrCode.trim().isEmpty) return;

    _isReviewing = true;
    notifyListeners();

    try {
      final result = await _repository.review(
        qrCode: qrCode.trim(),
        eventId: eventId,
      );
      _review = result;
    } on DioException catch (e) {
      _reviewError = e.error is AppError
          ? e.error as AppError
          : AppError(code: AppErrorCode.unknown);
    } catch (e, st) {
      AppLogger().error('[RedemptionReviewViewModel] review failed', e, st);
      _reviewError = AppError(code: AppErrorCode.unknown);
    } finally {
      _isReviewing = false;
      notifyListeners();
    }
  }

  /// From the Yes/No sheet: true on success, false on prizeSelectionInvalid
  /// (see [confirmInvalidStatus]); any other error rethrows.
  Future<bool> confirmReservation() async {
    final reservationId = _review?.reservationId;
    if (reservationId == null || _isConfirming) return false;

    _isConfirming = true;
    _confirmInvalidStatus = null;
    notifyListeners();

    try {
      final result = await _repository.confirm(reservationId: reservationId);
      _confirmResult = result;
      AnalyticsService.logStaffActionSelected(
        action: 'redemption_review_confirmed',
      );
      return true;
    } on DioException catch (e) {
      final error = e.error;
      if (error is AppError &&
          error.code == AppErrorCode.prizeSelectionInvalid) {
        _confirmInvalidStatus = error.details?['status'] as String?;
        return false;
      }
      rethrow;
    } finally {
      _isConfirming = false;
      notifyListeners();
    }
  }

  /// Clears everything after the result is dismissed so the camera can
  /// scan the next attendee.
  void resetForNextScan() {
    _review = null;
    _reviewError = null;
    _confirmResult = null;
    _confirmInvalidStatus = null;
    notifyListeners();
  }
}
