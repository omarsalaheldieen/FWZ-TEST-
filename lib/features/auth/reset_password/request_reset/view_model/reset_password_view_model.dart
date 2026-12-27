import 'package:country_picker/country_picker.dart';
import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/storage/reset_password_storage.dart';
import 'package:fwz/core/utils/phone_utils.dart';
import 'package:fwz/data/models/auth/reset_password_request.dart';
import 'package:fwz/data/repositories/auth_repository.dart';
import 'package:fwz/features/auth/reset_password/request_reset/model/reset_password_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ResetPasswordViewModel extends ChangeNotifier {
  final AuthRepository _authController = AuthRepository.instance;

  ResetPasswordModel _model = ResetPasswordModel();
  ResetPasswordModel get model => _model;

  final emailController = TextEditingController();
  final mobileController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// ISO code of the country picked in the phone field.
  String selectedIsoCode = PhoneUtils.defaultIsoCode;

  void updateCountry(Country country) {
    selectedIsoCode = country.countryCode;
    notifyListeners();
  }

  /// Error keys (the view translates them).
  String? emailServerError;
  String? phoneServerError;

  ResetPasswordViewModel() {
    emailController.addListener(_clearEmailError);
    mobileController.addListener(_clearPhoneError);
  }

  void _clearEmailError() {
    if (emailServerError != null) {
      emailServerError = null;
      formKey.currentState?.validate();
      notifyListeners();
    }
  }

  void _clearPhoneError() {
    if (phoneServerError != null) {
      phoneServerError = null;
      formKey.currentState?.validate();
      notifyListeners();
    }
  }

  ResetPasswordUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ResetPasswordUiModel(
      title: l.resetPassword,
      description: l.resetPasswordDescription,
      emailTab: l.email,
      mobileTab: l.mobileNo,
      emailLabel: l.email,
      emailHint: l.enterYourEmail,
      mobileLabel: l.mobileNumber,
      mobileHint: l.enterYourMobileNumber,
      sendCode: l.send,
      rememberPassword: l.rememberYourPassword,
      backToLogin: l.backToLogin,
      needHelp: l.needHelp,
      contactSupport: l.contactSupport,
    );
  }

  void toggleSelection(bool isEmail) {
    _model = _model.copyWith(isEmailSelected: isEmail);
    emailServerError = null;
    phoneServerError = null;
    notifyListeners();
  }

  bool get isValid {
    if (_model.isEmailSelected) {
      return emailController.text.contains('@');
    } else {
      return PhoneUtils.isValid(mobileController.text, selectedIsoCode);
    }
  }

  Future<void> sendCode(BuildContext context) async {
    if (!isValid) return;

    final identifier = _model.isEmailSelected
        ? emailController.text.trim()
        : PhoneUtils.toE164(mobileController.text, selectedIsoCode)!;

    final channel = _model.isEmailSelected ? 'EMAIL' : 'WHATSAPP';

    await ResetPasswordStorage.save(identifier: identifier, channel: channel);

    _isLoading = true;
    emailServerError = null;
    phoneServerError = null;
    notifyListeners();

    try {
      await _authController.requestResetPass(
        ResetPasswordRequest(identifier: identifier, channel: channel),
      );

      if (context.mounted) {
        context.push(AppRoutes.verifyResetPasswordOtp);
      }
    } on DioException catch (e) {
      if (e.error is AppError) {
        final exception = e.error as AppError;

        // Store the error key; the view translates it
        final errorKey = _mapErrorKey(exception.code, exception.details);

        if (_model.isEmailSelected) {
          emailServerError = errorKey;
        } else {
          phoneServerError = errorKey;
        }
      } else {
        if (_model.isEmailSelected) {
          emailServerError = AppErrorCode.unknown;
        } else {
          phoneServerError = AppErrorCode.unknown;
        }
      }
      notifyListeners();
      formKey.currentState?.validate();
    } catch (_) {
      if (_model.isEmailSelected) {
        emailServerError = AppErrorCode.unknown;
      } else {
        phoneServerError = AppErrorCode.unknown;
      }
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Maps error code → a key string the View will translate
  String _mapErrorKey(String code, Map<String, dynamic>? details) {
    switch (code) {
      case AppErrorCode.resourceNotFound:
        final resource = details?['resource'];
        if (resource == 'User') return 'user_not_found';
        return AppErrorCode.unknown;
      default:
        return AppErrorCode.unknown;
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    mobileController.dispose();
    super.dispose();
  }
}
