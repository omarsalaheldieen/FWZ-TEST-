import 'package:dio/dio.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/mixins/password_strength_mixin.dart';
import 'package:fwz/core/storage/signup_local_storage.dart';
import 'package:fwz/core/utils/credential_autofill.dart';
import 'package:fwz/core/utils/device_info_helper.dart';
import 'package:fwz/data/models/auth/complete_register_request.dart';
import 'package:fwz/data/repositories/auth_repository.dart';
import 'package:fwz/features/auth/create_password/model/create_password_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class CreatePasswordViewModel extends ChangeNotifier
    with PasswordStrengthMixin {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final AppStateProvider _appState;
  final SignUpLocalDataSource _localDataSource = SignUpLocalDataSource();

  /// Sign-up email, saved as the account name with the new password.
  late final String? email = _localDataSource.getCachedSignUpData()?.email;

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  final AuthRepository _authController = AuthRepository.instance;

  bool isLoading = false;
  String? errorMessage;

  /// Server rejection of the password itself, shown under the field.
  String? passwordError;

  CreatePasswordViewModel(this._appState);
  CreatePasswordUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return CreatePasswordUiModel(
      title: l.createPasswordTitle,
      subtitle: l.securePassword,
      newPassword: l.newPassword,
      confirmPassword: l.confirmPassword,
      enterNewPassword: l.enterNewPassword,
      confirmNewPassword: l.confirmNewPassword,
      passwordStrength: l.passwordStrength,
      minCharacters: l.minCharacters,
      oneUppercase: l.oneUppercase,
      oneLowercase: l.oneLowercase,
      oneNumber: l.oneNumber,
      passwordsMatch: l.passwordsMatch,
      createAccount: l.createAccount,
    );
  }

  /// Re-scores password strength.
  void onPasswordChanged(String value) {
    passwordError = null;
    errorMessage = null;
    scorePassword(value, confirmPasswordController.text);
    notifyListeners();
  }

  /// Re-scores so the bar reaches level 5 once both passwords match.
  void onConfirmPasswordChanged(String value) {
    onPasswordChanged(passwordController.text);
  }

  bool get passwordsMatch =>
      passwordController.text.isNotEmpty &&
      confirmPasswordController.text.isNotEmpty &&
      passwordController.text == confirmPasswordController.text;

  bool get isValid => isStrongEnough && passwordsMatch;

  void togglePassword() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  Future<void> createAccount(BuildContext context) async {
    if (!isValid) return;

    isLoading = true;
    errorMessage = null;
    passwordError = null;
    notifyListeners();

    try {
      final device = await DeviceInfoHelper.getDeviceInfo();

      final password = passwordController.text.trim();

      final request = CompleteRegisterRequest(
        password: password,
        deviceType: device.deviceType,
        deviceName: device.deviceName,
      );

      await _authController.completeRegister(request);
      await CredentialAutofill.commit(username: email, password: password);
      await _localDataSource.clearCachedData();
      // isNewUser: true → logs sign_up event instead of login
      await _appState.signIn(isNewUser: true);
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        final message = AppErrorMapper.map(inner, context);
        if (inner.code == AppErrorCode.validationFailed &&
            inner.details?.containsKey('password') == true) {
          passwordError = message;
        } else {
          errorMessage = message;
        }
      } else {
        errorMessage = AppErrorMapper.map(
          AppError(code: AppErrorCode.unknown),
          context,
        );
      }
    } catch (_) {
      errorMessage = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void toggleConfirmPassword() {
    obscureConfirmPassword = !obscureConfirmPassword;
    notifyListeners();
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
