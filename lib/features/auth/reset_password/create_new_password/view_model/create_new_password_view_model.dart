import 'package:fwz/core/extensions/string_masking.dart';
import 'package:fwz/core/mixins/password_strength_mixin.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/storage/reset_password_storage.dart';
import 'package:fwz/core/utils/credential_autofill.dart';
import 'package:fwz/data/models/auth/create_new_password_reset.dart';
import 'package:fwz/data/repositories/auth_repository.dart';
import 'package:fwz/features/auth/reset_password/create_new_password/model/create_new_password_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CreateNewPasswordViewModel extends ChangeNotifier
    with PasswordStrengthMixin {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  String? contact;
  String? identifier;
  String? channel;

  /// Email saved with the new password; null for WhatsApp resets.
  String? get autofillUsername => channel == 'EMAIL' ? identifier : null;

  final AuthRepository _authController = AuthRepository.instance;

  bool isLoading = false;
  String? errorMessage;

  Future<void> init() async {
    // ResetPasswordStorage.getIdentifier()/getChannel() are synchronous
    // (already-initialized AppStorage.prefs) — no real Future to await.
    identifier = ResetPasswordStorage.getIdentifier();
    channel = ResetPasswordStorage.getChannel();

    if (identifier != null && channel != null) {
      if (channel == 'EMAIL') {
        contact = identifier!.maskEmail();
      } else if (channel == 'WHATSAPP') {
        contact = identifier!.maskPhone();
      }
    }
  }

  CreateNewPasswordUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return CreateNewPasswordUiModel(
      title: l.resetYourPass,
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

    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final password = passwordController.text.trim();
      final request = CreateNewPasswordReset(password);

      await _authController.resetPass(request);
      await CredentialAutofill.commit(
        username: autofillUsername,
        password: password,
      );

      // Password reset completed
      await AnalyticsService.logPasswordReset();

      await ResetPasswordStorage.clear();

      if (context.mounted) {
        context.go(AppRoutes.login);
      }
    } catch (e) {
      errorMessage = e.toString();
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
