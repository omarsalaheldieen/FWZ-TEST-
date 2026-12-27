import 'package:fwz/core/utils/phone_utils.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class Validators {
  static String? validateName(BuildContext context, String? value) {
    final l = AppLocalizations.of(context)!;

    if (value == null || value.trim().isEmpty) {
      return l.insertUserName;
    }

    final trimmedValue = value.trim();

    if (RegExp(r'^[0-9]').hasMatch(trimmedValue)) {
      return l.nameStartsWithNumber;
    }

    // Allow only letters, numbers, underscores and hyphens
    final RegExp nameRegExp = RegExp(r'^[a-zA-Z0-9_-]+$');

    if (!nameRegExp.hasMatch(trimmedValue)) {
      return l.invalidUserName;
    }

    if (trimmedValue.length < 4) {
      return l.nameMinLength;
    }

    return null;
  }

  static String? validateEmail(BuildContext context, String? value) {
    final l = AppLocalizations.of(context)!;
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$');

    if (value == null || value.trim().isEmpty) {
      return l.insertEmail;
    } else if (!emailRegex.hasMatch(value.trim())) {
      return l.invalidEmail;
    }
    return null;
  }

  static String? validateOTP(BuildContext context, String? value) {
    final l = AppLocalizations.of(context)!;
    final otpRegex = RegExp(r'^\d{4,6}$');

    if (value == null || value.trim().isEmpty) {
      return l.insertOtp;
    } else if (!otpRegex.hasMatch(value.trim())) {
      return l.invalidOtp;
    }
    return null;
  }

  /// Same rule as the backend: a valid number for the [isoCode] country.
  static String? validateMobile(
    BuildContext context,
    String? value, {
    required String isoCode,
  }) {
    final l = AppLocalizations.of(context)!;

    if (value == null || value.trim().isEmpty) {
      return l.insertMobile;
    } else if (!PhoneUtils.isValid(value, isoCode)) {
      return l.invalidMobile;
    }
    return null;
  }

  static String? validatePassword(BuildContext context, String? value) {
    final l = AppLocalizations.of(context)!;

    if (value == null || value.trim().isEmpty) {
      return l.enterPassword;
    }

    if (value.length < 8) {
      return l.passwordMinLength;
    }

    return null;
  }

  static String? validateConfirmPassword(
    BuildContext context,
    String? value,
    String password,
  ) {
    final l = AppLocalizations.of(context)!;

    if (value != password) {
      return l.passwordsDoNotMatch;
    }
    return null;
  }

  static String? validateDiscordUsername(BuildContext context, String? value) {
    final l = AppLocalizations.of(context)!;
    final usernameRegex = RegExp(r'^[\w.]{2,32}$');

    if (value == null || value.trim().isEmpty) {
      return l.insertDiscordUsername;
    } else if (!usernameRegex.hasMatch(value.trim())) {
      return l.invalidDiscordUsername;
    }
    return null;
  }

  static String? validateInGameUid(BuildContext context, String? value) {
    final l = AppLocalizations.of(context)!;
    final uidRegex = RegExp(r'^\d{6,12}$');

    if (value == null || value.trim().isEmpty) {
      return l.insertInGameUid;
    } else if (!uidRegex.hasMatch(value.trim())) {
      return l.invalidUid;
    }
    return null;
  }

  static String? validateRequiredField(
    BuildContext context,
    String? value,
    String fieldName,
  ) {
    final l = AppLocalizations.of(context)!;

    if (value == null || value.trim().isEmpty) {
      return l.fieldCannotBeEmpty(fieldName);
    }
    return null;
  }
}
