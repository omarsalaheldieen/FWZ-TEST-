import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/data/models/user/change_contact_request.dart';
import 'package:fwz/data/repositories/profile_repository.dart';
import 'package:fwz/features/settings/reauth/model/reauth_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Verifies the current password for a reauth-required action.
class ReauthViewModel extends ChangeNotifier {
  final ProfileRepository _controller = ProfileRepository.instance;

  final passwordController = TextEditingController();
  bool obscurePassword = true;
  bool isLoading = false;
  String? passwordError;

  ReauthUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ReauthUiModel(
      pageTitle: l.reauthTitle,
      subtitle: l.reauthSubtitle,
      passwordLabel: l.changePasswordCurrent,
      passwordHint: l.changePasswordEnterCurrent,
      buttonLabel: l.continueText,
    );
  }

  /// Unused: CustomTextField toggles visibility itself.
  void toggleObscure() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  /// Unused: not wired to the field.
  void onPasswordChanged(String _) {
    if (passwordError != null) {
      passwordError = null;
      notifyListeners();
    }
  }

  /// True on success (the page then pops true).
  Future<bool> verify(BuildContext context) async {
    final password = passwordController.text.trim();
    if (password.isEmpty) return false;

    isLoading = true;
    passwordError = null;
    notifyListeners();

    try {
      await _controller.reauthWithPassword(
        ReauthPasswordRequest(password: password),
      );
      return true;
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        switch (inner.code) {
          case AppErrorCode.authInvalidCredentials:
          case AppErrorCode.authInvalidPassword:
            passwordError = AppErrorMapper.map(
              AppError(code: AppErrorCode.authInvalidPassword),
              context,
            );
            break;
          default:
            passwordError = AppErrorMapper.map(
              AppError(code: inner.code, details: inner.details),
              context,
            );
        }
      } else {
        passwordError = AppErrorMapper.map(
          AppError(code: AppErrorCode.unknown),
          context,
        );
      }
      return false;
    } catch (_) {
      passwordError = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }
}
