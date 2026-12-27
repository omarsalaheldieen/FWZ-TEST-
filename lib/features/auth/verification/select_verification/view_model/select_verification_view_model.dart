import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/extensions/string_masking.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/storage/signup_local_storage.dart';
import 'package:fwz/data/models/auth/send_otp_request.dart';
import 'package:fwz/data/repositories/auth_repository.dart';
import 'package:fwz/features/auth/verification/select_verification/model/select_verification_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class VerificationViewModel extends ChangeNotifier {
  final SignUpLocalDataSource _localDataSource = SignUpLocalDataSource();
  final AuthRepository _authController = AuthRepository.instance;

  List<VerificationMethodModel> _methods = [];
  bool _isLoading = false;

  // Error state
  bool hasError = false;
  String? errorMessage;

  // Cooldown timer (mirrors VerificationCodeViewModel)
  Timer? _timer;
  int _remainingSeconds = 0;
  bool get timerActive => _remainingSeconds > 0;
  String get formattedTime {
    final m = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  bool get isLoading => _isLoading;
  List<VerificationMethodModel> get methods => _methods;

  /// Restore persisted cooldown on page entry so the button stays locked
  /// even after back-navigation.
  Future<void> restoreCooldown() async {
    // SignUpLocalDataSource.getRemainingCooldownSeconds() is synchronous.
    final remaining = _localDataSource.getRemainingCooldownSeconds();
    if (remaining > 0) {
      _startTimer(remaining);
    }
  }

  /// Safely return selected method or null
  VerificationMethodModel? get selectedMethod {
    if (_methods.isEmpty) return null;
    return _methods.firstWhere(
      (e) => e.isSelected,
      orElse: () => _methods.first,
    );
  }

  /// UI Model (Localization)
  VerificationUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return VerificationUiModel(
      verificationCode: l.verificationCode,
      verificationSubtitle: l.verificationSubtitle,
      send: l.send,
      needHelp: l.needHelp,
      contactSupport: l.contactSupport,
      email: l.email,
      mobileNumber: l.mobileNumber,
    );
  }

  /// Load verification methods from cached data
  Future<void> loadVerificationMethods() async {
    // SignUpLocalDataSource.getCachedSignUpData() is synchronous.
    final cachedData = _localDataSource.getCachedSignUpData();
    if (cachedData == null) return;

    _methods = [
      if (cachedData.email != null && cachedData.email!.isNotEmpty)
        VerificationMethodModel(
          type: VerificationType.email,
          value: cachedData.email!.maskEmail(),
          isSelected: cachedData.selectedVerificationMethod == 'email',
          title: '',
        ),
      if (cachedData.whatsapp != null && cachedData.whatsapp!.isNotEmpty)
        VerificationMethodModel(
          type: VerificationType.whatsapp,
          value: cachedData.whatsapp!.maskPhone(),
          isSelected: cachedData.selectedVerificationMethod == 'whatsapp',
          title: '',
        ),
    ];

    // Default selection if none selected
    if (_methods.isNotEmpty && !_methods.any((m) => m.isSelected)) {
      _methods.first.isSelected = true;
      cachedData.selectedVerificationMethod =
          _methods.first.type == VerificationType.email ? 'email' : 'whatsapp';
      await _localDataSource.cacheSignUpData(cachedData);
    }

    notifyListeners();
  }

  /// Select a verification method
  void selectMethod(VerificationType type) async {
    for (final method in _methods) {
      method.isSelected = method.type == type;
    }

    final cachedData = _localDataSource.getCachedSignUpData();
    if (cachedData != null) {
      cachedData.selectedVerificationMethod = type == VerificationType.email
          ? 'email'
          : 'whatsapp';
      await _localDataSource.cacheSignUpData(cachedData);
    }

    notifyListeners();
  }

  /// Send OTP
  Future<void> sendCode(BuildContext context) async {
    if (selectedMethod == null || _isLoading) return;

    // Block if a cooldown is still active (from a previous send or rate-limit)
    if (_remainingSeconds > 0) return;

    hasError = false;
    errorMessage = null;
    _isLoading = true;
    notifyListeners();

    try {
      final cachedData = _localDataSource.getCachedSignUpData();
      if (cachedData == null) return;

      final isEmail = selectedMethod!.type == VerificationType.email;
      final channel = isEmail ? 'EMAIL' : 'WHATSAPP';

      final request = SendOtpRequest(
        channel: channel,
        identifier: isEmail
            ? cachedData.email ?? ''
            : cachedData.whatsapp ?? '',
      );

      await _authController.sendOtp(request);

      // Log OTP sent — context is 'signup'
      await AnalyticsService.logOtpSent(
        channel: channel.toLowerCase(),
        otpContext: 'signup',
      );

      // Persist the initial 60-second cooldown so VerificationCodePage
      // restores it correctly on first entry.
      _persistCooldown(60);

      if (context.mounted) {
        context.push(AppRoutes.verificationCode);
      }
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        final appError = AppError(code: inner.code, details: inner.details);
        hasError = true;
        errorMessage = AppErrorMapper.map(appError, context);
        if (inner.code == AppErrorCode.rateOtpLimitExceeded) {
          final retryAfter = inner.details?['retryAfter'];
          if (retryAfter != null) {
            final seconds = (retryAfter is int)
                ? retryAfter
                : int.tryParse(retryAfter.toString()) ?? 0;
            if (seconds > 0) {
              _startTimer(seconds);
              _persistCooldown(seconds);
            }
          }
        }
      } else {
        hasError = true;
        errorMessage = AppErrorMapper.map(
          AppError(code: AppErrorCode.unknown),
          context,
        );
      }
    } on AppError catch (e) {
      hasError = true;
      errorMessage = AppErrorMapper.map(
        AppError(code: e.code, details: e.details),
        context,
      );
      if (e.code == AppErrorCode.rateOtpLimitExceeded) {
        final retryAfter = e.details?['retryAfter'];
        if (retryAfter != null) {
          final seconds = (retryAfter is int)
              ? retryAfter
              : int.tryParse(retryAfter.toString()) ?? 0;
          if (seconds > 0) {
            _startTimer(seconds);
            _persistCooldown(seconds);
          }
        }
      }
    } catch (_) {
      hasError = true;
      errorMessage = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _persistCooldown(int seconds) {
    final endMs = DateTime.now().millisecondsSinceEpoch + seconds * 1000;
    _localDataSource.saveOtpCooldownEnd(endMs);
  }

  void _startTimer(int seconds) {
    _remainingSeconds = seconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        t.cancel();
        _localDataSource.saveOtpCooldownEnd(0);
        notifyListeners();
      }
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
