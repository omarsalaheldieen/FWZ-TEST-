import 'package:country_picker/country_picker.dart';
import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/storage/signup_local_storage.dart';
import 'package:fwz/core/utils/phone_utils.dart';
import 'package:fwz/data/models/auth/register_validate_request.dart';
import 'package:fwz/data/repositories/auth_repository.dart';
import 'package:fwz/features/auth/signup/model/signup_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SignUpViewModel extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();

  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  final SignUpLocalDataSource _localDataSource = SignUpLocalDataSource();
  final SignUpModel _model = SignUpModel();

  final AuthRepository _authController = AuthRepository.instance;

  /// ISO code of the country picked in the phone field.
  String selectedIsoCode = PhoneUtils.defaultIsoCode;

  void updateCountry(Country country) {
    selectedIsoCode = country.countryCode;
    notifyListeners();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Server errors
  String? userNameServerError;
  String? emailServerError;
  String? phoneServerError;
  String? generalServerError;

  SignUpViewModel() {
    fullNameController.addListener(_clearUsernameError);
    emailController.addListener(_clearEmailError);
    phoneController.addListener(_clearPhoneError);
  }

  void _clearUsernameError() {
    if (userNameServerError != null) {
      userNameServerError = null;
      formKey.currentState?.validate();
      notifyListeners();
    }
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

  void _clearServerErrors() {
    userNameServerError = null;
    emailServerError = null;
    phoneServerError = null;
    generalServerError = null;
  }

  SignUpUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return SignUpUiModel(
      signUpForFree: l.signUpForFree,
      createAccount: l.createAccount,
      userName: l.userName,
      userNameHint: l.userNameHint,
      email: l.email,
      emailHint: l.emailHint,
      mobileNumber: l.mobileNumber,
      signUp: l.signUp,
      signIn: l.signIn,
      alreadyHaveAccount: l.alreadyHaveAccount,
      signUpWithGoogle: l.signUpWithGoogle,
    );
  }

  Future<void> submit(BuildContext context) async {
    if (_isLoading) return;

    _clearServerErrors();

    if (!formKey.currentState!.validate()) return;

    _model
      ..userName = fullNameController.text.trim()
      ..email = emailController.text.trim()
      ..whatsapp = PhoneUtils.toE164(phoneController.text, selectedIsoCode);

    // The form validator already rejects invalid numbers
    if (_model.whatsapp == null) return;

    _setLoading(true);

    try {
      final request = RegisterValidateRequest(
        username: _model.userName!,
        email: _model.email!,
        phone: _model.whatsapp!,
      );

      await _authController.registerValidate(request);

      // New signup data = fresh session: wipe any OTP cooldown from a
      // previous attempt so the Send button is not locked on next page.
      await _localDataSource.clearCachedData();
      await _localDataSource.cacheSignUpData(_model);

      if (context.mounted) {
        context.push(AppRoutes.selectVerification);
      }
    } on DioException catch (e) {
      if (e.error is AppError) {
        final exception = e.error as AppError;

        final appError = AppError(
          code: exception.code,
          field: exception.field,
          details: exception.details,
        );

        // Field-level errors: store raw key so view can look up l10n string
        if (exception.code == AppErrorCode.resourceAlreadyExists) {
          switch (exception.field) {
            case 'username':
              userNameServerError = 'username_exists';
              break;
            case 'email':
              emailServerError = 'email_exists';
              break;
            case 'phone':
              phoneServerError = 'phone_exists';
              break;
            default:
              generalServerError = AppErrorMapper.map(appError, context);
          }
        } else if (exception.code == AppErrorCode.validationFailed &&
            exception.details?.containsKey('phone') == true) {
          phoneServerError = 'phone_invalid';
        } else {
          generalServerError = AppErrorMapper.map(appError, context);
        }
      } else {
        generalServerError = AppErrorMapper.map(
          AppError(code: AppErrorCode.unknown),
          context,
        );
      }

      notifyListeners();
      formKey.currentState?.validate();
    } catch (_) {
      generalServerError = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}
