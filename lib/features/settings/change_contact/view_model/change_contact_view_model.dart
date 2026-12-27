import 'package:country_picker/country_picker.dart';
import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/extensions/string_masking.dart';
import 'package:fwz/core/mixins/otp_timer_mixin.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/storage/user_storage.dart';
import 'package:fwz/core/utils/phone_utils.dart';
import 'package:fwz/data/models/user/change_contact_request.dart';
import 'package:fwz/data/models/user/user_model.dart';
import 'package:fwz/data/repositories/auth_repository.dart';
import 'package:fwz/data/repositories/profile_repository.dart';
import 'package:fwz/features/settings/change_contact/model/change_contact_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Change email or phone: tab state, the new-value submit (with reauth)
/// and the OTP confirm with resend cooldowns.
class ChangeContactViewModel extends ChangeNotifier with OtpTimerMixin {
  final ProfileRepository _controller = ProfileRepository.instance;
  final AuthRepository _authRepo = AuthRepository.instance;

  // Tab state
  ContactType _selectedTab;
  ContactType get selectedTab => _selectedTab;

  ChangeContactViewModel({ContactType initialTab = ContactType.email})
    : _selectedTab = initialTab {
    inputController.addListener(_clearInputErrorOnType);
  }

  void _clearInputErrorOnType() {
    if (inputError != null) {
      inputError = null;
      notifyListeners();
    }
  }

  void switchTab(ContactType tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    inputError = null;
    inputController.clear();
    selectedIsoCode = PhoneUtils.defaultIsoCode;
    notifyListeners();
  }

  // Cached user (loaded once)
  UserModel? _user;
  bool userLoaded = false;

  Future<void> loadUser() async {
    if (userLoaded) return;
    // UserStorage.getUser() is synchronous.
    _user = UserStorage.getUser();
    userLoaded = true;
    notifyListeners();
  }

  String get currentEmail => _user?.email ?? '';
  String get currentPhone => _user?.phone ?? '';
  bool get isEmailVerified => (_user?.emailVerifiedAt != null);
  bool get isPhoneVerified => (_user?.phoneVerifiedAt != null);

  // Step 1: input
  final inputController = TextEditingController();

  /// ISO code of the country picked in the phone field.
  String selectedIsoCode = PhoneUtils.defaultIsoCode;
  String? inputError;
  bool isSubmitting = false;

  void updateCountry(Country country) {
    selectedIsoCode = country.countryCode;
  }

  String get _submitValue {
    if (_selectedTab == ContactType.phone) {
      return PhoneUtils.toE164(inputController.text, selectedIsoCode) ?? '';
    }
    return inputController.text.trim();
  }

  // Step 2: OTP
  final int codeLength = 6;
  final TextEditingController otpController = TextEditingController();
  final FocusNode otpFocusNode = FocusNode();
  bool isVerifying = false;
  bool hasOtpError = false;
  String? otpError;

  // OTP helpers
  String get enteredCode => otpController.text;
  bool get isCodeComplete => enteredCode.length == codeLength;
  bool get isResending => _isResending;
  bool _isResending = false;

  void onOtpChanged(String value) {
    if (hasOtpError && value.isNotEmpty) {
      hasOtpError = false;
      otpError = null;
      Future.microtask(notifyListeners);
    }
  }

  void onOtpCompleted(String value) {
    notifyListeners();
  }

  void _clearOtp() {
    otpController.clear();
    otpFocusNode.requestFocus();
  }

  // Analytics channel
  String get _analyticsChannel =>
      _selectedTab == ContactType.email ? 'email' : 'phone';

  // Analytics context
  String get _analyticsContext =>
      _selectedTab == ContactType.email ? 'change_email' : 'change_phone';

  // Step 1: submit
  Future<void> submitChange(BuildContext context) async {
    final value = _submitValue;
    if (value.isEmpty) return;

    isSubmitting = true;
    inputError = null;
    notifyListeners();

    try {
      if (_selectedTab == ContactType.email) {
        await _controller.changeEmail(ChangeEmailRequest(newEmail: value));
      } else {
        await _controller.changePhone(ChangePhoneRequest(newPhone: value));
      }

      await AnalyticsService.logOtpSent(
        channel: _analyticsChannel,
        otpContext: _analyticsContext,
      );

      if (context.mounted) {
        startOtpTimer(60);
        final route = _selectedTab == ContactType.email
            ? AppRoutes.changeEmailConfirm
            : AppRoutes.changePhoneConfirm;
        context.push(route, extra: this);
      }
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        if (inner.code == AppErrorCode.forbiddenReauthRequired) {
          if (context.mounted) {
            final ok = await context.push<bool>(AppRoutes.reauth);
            if (ok == true && context.mounted) {
              isSubmitting = false;
              notifyListeners();
              await submitChange(context);
              return;
            }
          }
        } else {
          inputError = AppErrorMapper.map(
            AppError(code: inner.code, details: inner.details),
            context,
          );
        }
      } else {
        inputError = AppErrorMapper.map(
          AppError(code: AppErrorCode.unknown),
          context,
        );
      }
    } catch (_) {
      inputError = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  // Step 2: verify the OTP
  Future<void> confirmChange(BuildContext context) async {
    if (!isCodeComplete || isVerifying) return;

    isVerifying = true;
    hasOtpError = false;
    otpError = null;
    notifyListeners();

    try {
      final req = ConfirmContactChangeRequest(code: enteredCode);
      if (_selectedTab == ContactType.email) {
        await _controller.confirmEmailChange(req);
      } else {
        await _controller.confirmPhoneChange(req);
      }

      await AnalyticsService.logOtpVerified(
        channel: _analyticsChannel,
        otpContext: _analyticsContext,
      );
      await AnalyticsService.logContactChanged(type: _analyticsChannel);

      // Refresh local user so profile reflects new email/phone
      await _authRepo.getProfile();

      if (context.mounted) {
        context.pop();
        context.pop();
      }
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        hasOtpError = true;
        otpError = AppErrorMapper.map(
          AppError(code: inner.code, details: inner.details),
          context,
        );
        if (inner.code == AppErrorCode.authOtpInvalid) {
          _shouldClearOtp = true;
          await AnalyticsService.logOtpFailed(
            channel: _analyticsChannel,
            otpContext: _analyticsContext,
          );
        }
      } else {
        hasOtpError = true;
        otpError = AppErrorMapper.map(
          AppError(code: AppErrorCode.unknown),
          context,
        );
      }
    } catch (_) {
      hasOtpError = true;
      otpError = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    } finally {
      isVerifying = false;
      notifyListeners();
      if (_shouldClearOtp) {
        _shouldClearOtp = false;
        _clearOtp();
      }
    }
  }

  bool _shouldClearOtp = false;

  // Resend OTP
  Future<void> resend(BuildContext context) async {
    if (!canResend || _isResending) return;

    _isResending = true;
    notifyListeners();

    try {
      final value = _submitValue;
      if (_selectedTab == ContactType.email) {
        await _controller.changeEmail(ChangeEmailRequest(newEmail: value));
      } else {
        await _controller.changePhone(ChangePhoneRequest(newPhone: value));
      }

      await AnalyticsService.logOtpResent(
        channel: _analyticsChannel,
        otpContext: _analyticsContext,
      );

      recordResend();
      startOtpTimer(nextCooldown);
      _clearOtp();
    } catch (_) {
      // Ignored: the original OTP is still valid
    } finally {
      _isResending = false;
      notifyListeners();
    }
  }

  // OTP page UI (masks the new value the user typed)
  String get maskedOtpDestination {
    final value = _submitValue;
    if (value.isEmpty) return '';
    if (_selectedTab == ContactType.email) return value.maskEmail();
    return value.maskPhone();
  }

  bool get isCurrentContactVerified => true;

  bool get isOtpChannelEmail =>
      (_user?.otpChannel ?? '').toUpperCase().trim() == 'EMAIL';

  String otpPageTitle(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return _selectedTab == ContactType.email
        ? l.otpVerifyEmailTitle
        : l.otpVerifyPhoneTitle;
  }

  /// Unused: the OTP page's subtitle repeats otpPageTitle instead.
  String otpSubtitle(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return _selectedTab == ContactType.email
        ? l.otpSubtitleEmail
        : l.otpSubtitlePhone;
  }

  ChangeContactUiModel getInputUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ChangeContactUiModel(
      pageTitle: l.profileChangeEmailOrPhone,
      emailTabLabel: l.changeEmail,
      phoneTabLabel: l.changeMobileNo,
      emailFieldLabel: l.email,
      emailFieldHint: l.emailHint,
      phoneFieldLabel: l.mobileNumber,
      phoneFieldHint: l.insertMobile,
      buttonLabel: l.sendVerificationCode,
      currentEmailLabel: l.currentEmail,
      currentPhoneLabel: l.currentMobileNo,
      verifiedLabel: l.verified,
      infoBannerText: l.changeContactBanner,
      type: _selectedTab,
    );
  }

  @override
  void dispose() {
    disposeOtpTimer();
    inputController.dispose();
    otpController.dispose();
    otpFocusNode.dispose();
    super.dispose();
  }
}
