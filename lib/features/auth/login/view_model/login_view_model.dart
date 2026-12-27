import 'package:dio/dio.dart';
import 'package:fwz/common/sheets/account_restored_sheet.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/utils/credential_autofill.dart';
import 'package:fwz/core/utils/device_info_helper.dart';
import 'package:fwz/data/models/auth/login_request.dart';
import 'package:fwz/data/repositories/auth_repository.dart';
import 'package:fwz/features/auth/login/model/login_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class LoginViewModel extends ChangeNotifier {
  final AppStateProvider _appState;
  final formKey = GlobalKey<FormState>();

  String? _identifierErrorCode;
  String? _passwordErrorCode;

  String? get identifierErrorCode => _identifierErrorCode;
  String? get passwordErrorCode => _passwordErrorCode;

  final loginIdentifierController = TextEditingController();
  final passwordController = TextEditingController();
  final AuthRepository _authController = AuthRepository.instance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _disposed = false;

  // Account picked from the saved-accounts sheet (not offered for saving again)
  String? _pickedIdentifier;
  String? _pickedPassword;

  LoginViewModel(this._appState) {
    loginIdentifierController.addListener(_clearIdentifierError);
    passwordController.addListener(_clearPasswordError);
  }

  bool get _fieldsEmpty =>
      loginIdentifierController.text.isEmpty && passwordController.text.isEmpty;

  /// One tap: when the page opens empty, the saved-passwords sheet appears;
  /// picking an account fills the fields and signs in.
  void offerSavedAccountOnOpen(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_fieldsEmpty) return;
      final picked = await CredentialAutofill.pickSaved();
      // Closed, nothing saved, or the user started typing meanwhile
      if (_disposed || picked == null || !_fieldsEmpty || _isLoading) return;

      _pickedIdentifier = picked.username.trim();
      _pickedPassword = picked.password.trim();
      loginIdentifierController.text = picked.username;
      passwordController.text = picked.password;
      if (context.mounted) await submit(context);
    });
  }

  LoginUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return LoginUiModel(
      welcomeBack: l.welcomeBack,
      loginToYourAccount: l.loginToYourAccount,
      loginIdentifier: l.loginIdentifier,
      loginIdentifierHint: l.loginIdentifierHint,
      password: l.password,
      passwordHint: l.enterPassword,
      signUp: l.signUp,
      signIn: l.signIn,
      didntHaveAccount: l.didntHaveAccount,
      rememberMe: l.rememberMe,
      forgetPassword: l.forgetPassword,
    );
  }

  void _clearIdentifierError() {
    if (_identifierErrorCode != null) {
      _identifierErrorCode = null;
      formKey.currentState?.validate();
      notifyListeners();
    }
  }

  void _clearPasswordError() {
    if (_passwordErrorCode != null) {
      _passwordErrorCode = null;
      formKey.currentState?.validate();
      notifyListeners();
    }
  }

  void _clearBackendErrors() {
    _identifierErrorCode = null;
    _passwordErrorCode = null;
  }

  Future<void> submit(BuildContext context) async {
    _clearBackendErrors();

    if (!formKey.currentState!.validate()) return;

    _setLoading(true);

    try {
      final device = await DeviceInfoHelper.getDeviceInfo();

      final identifier = loginIdentifierController.text.trim();
      final password = passwordController.text.trim();

      final request = LoginRequest(
        identifier: identifier,
        password: password,
        deviceType: device.deviceType,
        deviceName: device.deviceName,
      );

      final result = await _authController.login(request);
      await CredentialAutofill.commit(
        username: identifier,
        password: password,
        alreadySaved:
            identifier == _pickedIdentifier && password == _pickedPassword,
      );

      if (result.accountRestored) {
        // Show the sheet FIRST — user must tap "Get Started" to proceed.
        // The sheet itself calls signIn() so navigation happens after dismiss.
        if (context.mounted) {
          await showAccountRestoredSheet(
            context,
            onGetStarted: () => _appState.signIn(),
          );
        }
      } else {
        await _appState.signIn();
      }
    } on DioException catch (e) {
      final exception = e.error;

      if (exception is AppError) {
        if (exception.code == AppErrorCode.authInvalidCredentials ||
            exception.code == AppErrorCode.authLoginLocked ||
            exception.code == AppErrorCode.authAccountLocked) {
          _identifierErrorCode = exception.code;
          _passwordErrorCode = exception.code;
        } else {
          _identifierErrorCode = exception.code;
        }

        notifyListeners();
        formKey.currentState!.validate();
      }
    } catch (_) {
      _identifierErrorCode = AppErrorCode.unknown;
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
    _disposed = true;
    loginIdentifierController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
