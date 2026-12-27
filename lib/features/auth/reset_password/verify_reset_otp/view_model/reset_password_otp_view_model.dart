import 'dart:async';

import 'package:fwz/core/extensions/string_masking.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/storage/reset_password_storage.dart';
import 'package:fwz/data/models/auth/reset_password_request.dart';
import 'package:fwz/data/models/auth/verify_otp_request.dart';
import 'package:fwz/data/repositories/auth_repository.dart';
import 'package:fwz/features/auth/otp_code/view_model/otp_code_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Password-reset OTP: contact from ResetPasswordStorage.
class ResetPasswordOtpViewModel extends OtpCodeViewModel {
  final AuthRepository _authController = AuthRepository.instance;

  String? identifier;
  String? channel;

  /// Maps the stored channel string to the analytics channel value.
  String _analyticsChannel() {
    switch (channel?.toUpperCase()) {
      case 'EMAIL':
        return 'email';
      case 'WHATSAPP':
        return 'whatsapp';
      default:
        return channel?.toLowerCase() ?? 'unknown';
    }
  }

  @override
  Future<void> init() async {
    identifier = ResetPasswordStorage.getIdentifier();
    channel = ResetPasswordStorage.getChannel();

    if (identifier != null && channel != null) {
      if (channel == 'EMAIL') {
        contact = identifier!.maskEmail();
      } else if (channel == 'WHATSAPP') {
        contact = identifier!.maskPhone();
      }
    }

    startOtpTimer(60);

    isLoading = false;
    notifyListeners();
  }

  @override
  Future<void> submitCode(String code) =>
      _authController.verifyResetPassOtp(VerifyOtpRequest(code));

  @override
  Future<void> onCodeAccepted(BuildContext context) async {
    unawaited(
      AnalyticsService.logOtpVerified(
        channel: _analyticsChannel(),
        otpContext: 'reset',
      ),
    );
    if (context.mounted) context.go(AppRoutes.createNewPassword);
  }

  @override
  Future<void> onCodeRejected(String errorCode) async {
    unawaited(
      AnalyticsService.logOtpFailed(
        channel: _analyticsChannel(),
        otpContext: 'reset',
      ),
    );
  }

  @override
  Future<void> resendCode(BuildContext context) async {
    if (!canResend || isResending) return;

    identifier = ResetPasswordStorage.getIdentifier();
    channel = ResetPasswordStorage.getChannel();
    if (identifier == null || channel == null) return;

    isResending = true;
    notifyListeners();

    final request = ResetPasswordRequest(
      channel: channel!,
      identifier: identifier!,
    );

    try {
      await _authController.requestResetPass(request);
      recordResend();
      startOtpTimer(nextCooldown);
      clearCode();
      unawaited(
        AnalyticsService.logOtpResent(
          channel: _analyticsChannel(),
          otpContext: 'reset',
        ),
      );
    } catch (_) {
      // Ignored: the original OTP is still valid
    } finally {
      isResending = false;
      notifyListeners();
    }
  }
}
