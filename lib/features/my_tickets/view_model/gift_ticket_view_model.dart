import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/data/models/ticket/ticket_transfer_model.dart';
import 'package:fwz/data/repositories/user_ticket_repository.dart';
import 'package:material_ui/material_ui.dart';

enum GiftStep { chooseMethod, enterUsername, confirm, success }

/// Gift flow state: choose a method, verify the recipient, confirm, submit.
class GiftTicketViewModel extends ChangeNotifier {
  final String userTicketId;

  GiftTicketViewModel({required this.userTicketId}) {
    // Re-enables Continue as the user types (the controller doesn't notify).
    usernameController.addListener(notifyListeners);
  }

  // State
  GiftStep _step = GiftStep.chooseMethod;
  GiftStep get step => _step;

  TicketTransferMethod? _method;
  TicketTransferMethod? get method => _method;

  final TextEditingController usernameController = TextEditingController();

  String? _qrCode;
  String? get qrCode => _qrCode;

  // Recipient preview, verified before the confirm step
  bool _isPreviewing = false;
  bool get isPreviewing => _isPreviewing;

  TicketTransferRecipient? _verifiedRecipient;
  TicketTransferRecipient? get verifiedRecipient => _verifiedRecipient;

  /// Username-step error, kept apart from the submit [error].
  String? _usernameError;
  String? get usernameError => _usernameError;

  /// QR preview error, read once to build the "scan again" sheet.
  String? _qrPreviewError;
  String? get qrPreviewError => _qrPreviewError;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  String? _error;
  String? get error => _error;

  TicketTransferResult? _result;
  TicketTransferResult? get result => _result;

  bool get canContinueUsername => usernameController.text.trim().isNotEmpty;

  // Step transitions
  void goToUsernameStep() {
    _method = TicketTransferMethod.username;
    _step = GiftStep.enterUsername;
    _error = null;
    _usernameError = null;
    notifyListeners();
  }

  void backToMethodChoice() {
    _method = null;
    _step = GiftStep.chooseMethod;
    _error = null;
    _verifiedRecipient = null;
    notifyListeners();
  }

  void backToUsernameEntry() {
    _step = GiftStep.enterUsername;
    _error = null;
    _verifiedRecipient = null;
    notifyListeners();
  }

  // Recipient preview
  /// Verifies the username; moves to confirm, or sets [usernameError].
  Future<void> confirmUsername(BuildContext context) async {
    if (!canContinueUsername || _isPreviewing) return;
    _isPreviewing = true;
    _usernameError = null;
    notifyListeners();

    try {
      final recipient = await UserTicketRepository.instance
          .previewRecipientTransfer(
            userTicketId: userTicketId,
            method: TicketTransferMethod.username,
            username: usernameController.text.trim(),
          );
      _verifiedRecipient = recipient;
      _method = TicketTransferMethod.username;
      _step = GiftStep.confirm;
      _error = null;
    } on DioException catch (e) {
      final inner = e.error;
      _usernameError = AppErrorMapper.mapTicketTransfer(
        inner is AppError ? inner : AppError(code: AppErrorCode.unknown),
        context,
      );
    } catch (_) {
      _usernameError = AppErrorMapper.mapTicketTransfer(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    } finally {
      _isPreviewing = false;
      notifyListeners();
    }
  }

  /// Verifies a scanned code: true moves to confirm, false sets
  /// [qrPreviewError] for the caller's "scan again" sheet.
  Future<bool> previewQr(BuildContext context, String code) async {
    _isPreviewing = true;
    _qrPreviewError = null;
    notifyListeners();

    try {
      final recipient = await UserTicketRepository.instance
          .previewRecipientTransfer(
            userTicketId: userTicketId,
            method: TicketTransferMethod.qr,
            recipientQrCode: code,
          );
      _verifiedRecipient = recipient;
      _method = TicketTransferMethod.qr;
      _qrCode = code;
      _step = GiftStep.confirm;
      _error = null;
      return true;
    } on DioException catch (e) {
      final inner = e.error;
      _qrPreviewError = AppErrorMapper.mapTicketTransfer(
        inner is AppError ? inner : AppError(code: AppErrorCode.unknown),
        context,
      );
      return false;
    } catch (_) {
      _qrPreviewError = AppErrorMapper.mapTicketTransfer(
        AppError(code: AppErrorCode.unknown),
        context,
      );
      return false;
    } finally {
      _isPreviewing = false;
      notifyListeners();
    }
  }

  // Submit
  Future<void> submit(BuildContext context) async {
    if (_isSubmitting || _method == null) return;
    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      final res = await UserTicketRepository.instance.transferTicket(
        userTicketId: userTicketId,
        method: _method!,
        username: _method == TicketTransferMethod.username
            ? usernameController.text.trim()
            : null,
        recipientQrCode: _method == TicketTransferMethod.qr ? _qrCode : null,
      );
      _result = res;
      _step = GiftStep.success;
      // The gifted ticket left this account: its saved list is stale.
      unawaited(ApiCache.instance.invalidatePath(ApiEndpoints.userTicketsMe));
    } on DioException catch (e) {
      final inner = e.error;
      _error = AppErrorMapper.mapTicketTransfer(
        inner is AppError ? inner : AppError(code: AppErrorCode.unknown),
        context,
      );
    } catch (_) {
      _error = AppErrorMapper.mapTicketTransfer(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    usernameController.removeListener(notifyListeners);
    usernameController.dispose();
    super.dispose();
  }
}
