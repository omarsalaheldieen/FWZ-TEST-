import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/extensions/string_masking.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/storage/signup_local_storage.dart';
import 'package:fwz/data/models/auth/send_otp_request.dart';
import 'package:fwz/data/models/auth/verify_otp_request.dart';
import 'package:fwz/data/repositories/auth_repository.dart';
import 'package:fwz/features/auth/otp_code/view_model/otp_code_view_model.dart';
import 'package:fwz/features/auth/signup/model/signup_model.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Sign-up OTP: contact from the cached sign-up data; the cooldown
/// survives leaving and reopening the screen.
class VerificationCodeViewModel extends OtpCodeViewModel {
  final SignUpLocalDataSource _localDataSource = SignUpLocalDataSource();
  final AuthRepository _authController = AuthRepository.instance;

  SignUpModel? _cachedData;

  String get _analyticsChannel =>
      _cachedData?.selectedVerificationMethod == 'email' ? 'email' : 'whatsapp';

  @override
  Future<void> init() async {
    _cachedData = _localDataSource.getCachedSignUpData();

    if (_cachedData != null) {
      if (_cachedData!.selectedVerificationMethod == 'email') {
        contact = _cachedData!.email?.maskEmail();
      } else {
        contact = _cachedData!.whatsapp?.maskPhone();
      }
    }

    // Restore the saved cooldown (the screen may have been reopened)
    final persisted = _localDataSource.getRemainingCooldownSeconds();
    if (persisted > 0) {
      startOtpTimer(persisted);
    } else {
      startOtpTimer(60);
      _persistCooldown(60);
    }

    isLoading = false;
    notifyListeners();
  }

  void _persistCooldown(int seconds) {
    final endMs = DateTime.now().millisecondsSinceEpoch + seconds * 1000;
    _localDataSource.saveOtpCooldownEnd(endMs);
  }

  @override
  Future<void> submitCode(String code) =>
      _authController.verifyOtp(VerifyOtpRequest(code));

  @override
  Future<void> onCodeAccepted(BuildContext context) async {
    await AnalyticsService.logOtpVerified(
      channel: _analyticsChannel,
      otpContext: 'signup',
    );
    if (context.mounted) context.go(AppRoutes.createPassword);
  }

  @override
  Future<void> onCodeRejected(String errorCode) async {
    if (errorCode != AppErrorCode.authOtpInvalid) return;
    await AnalyticsService.logOtpFailed(
      channel: _analyticsChannel,
      otpContext: 'signup',
    );
  }

  @override
  Future<void> resendCode(BuildContext context) async {
    if (!canResend || _cachedData == null || isResending) return;

    isResending = true;
    hasError = false;
    errorMessage = null;
    notifyListeners();

    final isEmail = _cachedData!.selectedVerificationMethod == 'email';
    final channel = isEmail ? 'EMAIL' : 'WHATSAPP';

    final request = SendOtpRequest(
      channel: channel,
      identifier: isEmail
          ? _cachedData!.email ?? ''
          : _cachedData!.whatsapp ?? '',
    );

    try {
      await _authController.sendOtp(request);
      await AnalyticsService.logOtpResent(
        channel: channel.toLowerCase(),
        otpContext: 'signup',
      );

      recordResend();
      final cooldown = nextCooldown;
      startOtpTimer(cooldown);
      _persistCooldown(cooldown);
      clearCode();
    } on DioException catch (e) {
      final inner = e.error;
      _showResendError(
        inner is AppError ? inner : AppError(code: AppErrorCode.unknown),
        context,
      );
    } on AppError catch (e) {
      _showResendError(e, context);
    } catch (_) {
      // Ignored: the original OTP is still valid
    } finally {
      isResending = false;
      notifyListeners();
    }
  }

  /// Shows [error]; a rate limit with `retryAfter` locks resend that long.
  void _showResendError(AppError error, BuildContext context) {
    hasError = true;
    errorMessage = AppErrorMapper.map(
      AppError(code: error.code, details: error.details),
      context,
    );
    if (error.code != AppErrorCode.rateOtpLimitExceeded) return;
    final retryAfter = error.details?['retryAfter'];
    if (retryAfter == null) return;
    final seconds = retryAfter is int
        ? retryAfter
        : int.tryParse(retryAfter.toString()) ?? 0;
    if (seconds > 0) {
      startOtpTimer(seconds);
      _persistCooldown(seconds);
    }
  }

  @override
  void onOtpTimerExpired() {
    // Clear the saved cooldown so the next init doesn't re-lock
    _localDataSource.saveOtpCooldownEnd(0);
  }
}
