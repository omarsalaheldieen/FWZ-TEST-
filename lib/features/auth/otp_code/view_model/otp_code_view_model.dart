import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/mixins/otp_timer_mixin.dart';
import 'package:fwz/features/auth/otp_code/model/otp_code_ui_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Shared state and verify flow of the 6-digit OTP screens (sign-up and
/// password reset). Subclasses load the contact, submit and resend.
abstract class OtpCodeViewModel extends ChangeNotifier with OtpTimerMixin {
  // One controller + focus node for OtpInputWidget
  final TextEditingController otpController = TextEditingController();
  final FocusNode otpFocusNode = FocusNode();

  bool isLoading = true;
  bool isVerifying = false;
  bool isResending = false;
  bool hasError = false;

  String? errorMessage;
  String? contact;

  final int codeLength = 6;

  String get enteredCode => otpController.text;
  bool get isComplete => enteredCode.length == codeLength;

  bool _shouldClearCode = false;

  // Hooks
  /// Reads the contact and starts the countdown; ends with isLoading false.
  Future<void> init();

  /// Sends the entered [code] to the server; throws when it is rejected.
  @protected
  Future<void> submitCode(String code);

  /// The code was accepted: analytics, then navigation if still mounted.
  @protected
  Future<void> onCodeAccepted(BuildContext context);

  /// The server rejected the code with [errorCode] (analytics).
  @protected
  Future<void> onCodeRejected(String errorCode);

  Future<void> resendCode(BuildContext context);

  OtpCodeUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return OtpCodeUiModel(
      enterCode: l.enterCodeTitle,
      verificationSubtitle: l.verificationSent,
      verify: l.verifyButton,
      didntReceive: l.didntReceiveCode,
      resend: l.resend,
      needHelp: l.needHelp,
      contactSupport: l.contactSupport,
    );
  }

  // OtpInputWidget.onChanged: clears the error only when a digit is typed
  // (an empty value means the code was cleared programmatically).
  void onCodeChanged(String value) {
    if (hasError && value.isNotEmpty) {
      hasError = false;
      errorMessage = null;
      Future.microtask(notifyListeners);
    }
  }

  // Called by OtpInputWidget.onCompleted (all digits entered)
  void onCodeCompleted(String value) {
    notifyListeners(); // refresh isComplete / button state
  }

  Future<void> verifyCode(BuildContext context) async {
    if (!isComplete || isVerifying) return;

    isVerifying = true;
    hasError = false;
    errorMessage = null;
    notifyListeners();

    try {
      await submitCode(enteredCode);
      await onCodeAccepted(context);
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        await _reject(inner, context);
      } else {
        _showUnknownError(context);
      }
    } on AppError catch (e) {
      await _reject(e, context);
    } catch (_) {
      _showUnknownError(context);
    } finally {
      isVerifying = false;
      // Notify first so the error renders, then clear the boxes
      notifyListeners();
      if (_shouldClearCode) {
        _shouldClearCode = false;
        clearCode();
      }
    }
  }

  Future<void> _reject(AppError error, BuildContext context) async {
    hasError = true;
    errorMessage = AppErrorMapper.map(
      AppError(code: error.code, details: error.details),
      context,
    );
    if (error.code == AppErrorCode.authOtpInvalid) _shouldClearCode = true;
    await onCodeRejected(error.code);
  }

  void _showUnknownError(BuildContext context) {
    hasError = true;
    errorMessage = AppErrorMapper.map(
      AppError(code: AppErrorCode.unknown),
      context,
    );
  }

  @protected
  void clearCode() {
    otpController.clear();
    otpFocusNode.requestFocus();
  }

  @override
  void dispose() {
    disposeOtpTimer();
    otpController.dispose();
    otpFocusNode.dispose();
    super.dispose();
  }
}
