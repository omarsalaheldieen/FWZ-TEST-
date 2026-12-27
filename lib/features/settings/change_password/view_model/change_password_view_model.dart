import 'package:dio/dio.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/mixins/password_strength_mixin.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/utils/credential_autofill.dart';
import 'package:fwz/data/models/user/change_password_request.dart';
import 'package:fwz/data/repositories/profile_repository.dart';
import 'package:fwz/features/settings/change_password/model/change_password_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Change password: field state, strength scoring and the submit.
class ChangePasswordViewModel extends ChangeNotifier
    with PasswordStrengthMixin {
  final ProfileRepository _controller = ProfileRepository.instance;

  // Controllers
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Visibility toggles
  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;

  // State
  bool isLoading = false;
  bool success = false; // Unused: set but never read
  bool showSuccessDialog = false;

  // Field-level API errors (cleared on the next input)
  String? currentPasswordError; // AUTH_INVALID_CREDENTIALS
  String? newPasswordError; // BAD_REQUEST_PASSWORD_UNCHANGED

  // UI model
  ChangePasswordUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ChangePasswordUiModel(
      title: l.changePasswordTitle,
      subtitle: l.changePasswordSubtitle,
      currentPassword: l.changePasswordCurrent,
      enterCurrentPassword: l.changePasswordEnterCurrent,
      newPassword: l.newPassword,
      enterNewPassword: l.enterNewPassword,
      confirmPassword: l.confirmPassword,
      confirmNewPassword: l.confirmNewPassword,
      passwordStrength: l.passwordStrength,
      minCharacters: l.minCharacters,
      oneUppercase: l.oneUppercase,
      oneLowercase: l.oneLowercase,
      oneNumber: l.oneNumber,
      passwordsMatch: l.passwordsMatch,
      changePassword: l.changePasswordButton,
    );
  }

  // Visibility toggles
  void toggleCurrent() {
    obscureCurrent = !obscureCurrent;
    notifyListeners();
  }

  void toggleNew() {
    obscureNew = !obscureNew;
    notifyListeners();
  }

  void toggleConfirm() {
    obscureConfirm = !obscureConfirm;
    notifyListeners();
  }

  // Clear field errors when the user edits
  void onCurrentPasswordChanged(String _) {
    if (currentPasswordError != null) {
      currentPasswordError = null;
      notifyListeners();
    }
  }

  void onConfirmPasswordChanged(String _) {
    if (newPasswordError != null) newPasswordError = null;
    // Re-score: a matching confirmation adds the 5th bar
    onNewPasswordChanged(newPasswordController.text);
  }

  // Password strength
  void onNewPasswordChanged(String value) {
    // Editing the new password also clears the same-password error
    newPasswordError = null;
    scorePassword(value, confirmPasswordController.text);
    notifyListeners();
  }

  // Validation
  bool get currentFilled => currentPasswordController.text.isNotEmpty;

  bool get passwordsMatch =>
      newPasswordController.text.isNotEmpty &&
      confirmPasswordController.text.isNotEmpty &&
      newPasswordController.text == confirmPasswordController.text;

  bool get isValid => currentFilled && isStrongEnough && passwordsMatch;

  // Submit
  Future<void> changePassword(BuildContext context) async {
    if (!isValid) return;

    final email = context.read<UserProvider>().user?.email;

    isLoading = true;
    currentPasswordError = null;
    newPasswordError = null;
    success = false;
    notifyListeners();

    try {
      final newPassword = newPasswordController.text.trim();
      final request = ChangePasswordRequest(
        currentPassword: currentPasswordController.text.trim(),
        newPassword: newPassword,
      );

      await _controller.changePassword(request);
      await CredentialAutofill.commit(username: email, password: newPassword);

      await AnalyticsService.logPasswordChanged();

      success = true;
      showSuccessDialog = true;
      notifyListeners();
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        final l = AppLocalizations.of(context)!;
        switch (inner.code) {
          case AppErrorCode.authInvalidCredentials:
            currentPasswordError = l.changePasswordErrorInvalidCurrent;
            break;
          case AppErrorCode.badRequestPasswordUnchanged:
            newPasswordError = l.changePasswordErrorSamePassword;
            break;
          case AppErrorCode.authSessionExpired:
          case AppErrorCode.authTokenInvalid:
            if (context.mounted) Navigator.of(context).pop();
            break;
          default:
            currentPasswordError = AppErrorMapper.map(
              AppError(code: inner.code, details: inner.details),
              context,
            );
        }
      } else {
        currentPasswordError = AppErrorMapper.map(
          AppError(code: AppErrorCode.unknown),
          context,
        );
      }
    } catch (_) {
      currentPasswordError = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
