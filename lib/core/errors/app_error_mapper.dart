import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/network/overload/server_overload.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class AppErrorMapper {
  static String map(AppError error, BuildContext context) {
    final l = AppLocalizations.of(context)!;
    switch (error.code) {
      case AppErrorCode.authSignupExpired:
        return l.errorSignupExpired;

      case AppErrorCode.authTransactionalTokenInvalid:
        return l.errorTransactionalTokenInvalid;

      case AppErrorCode.authInvalidCredentials:
        return l.errorInvalidCredentials;

      case AppErrorCode.resourceNotFound:
        final resource = error.details?['resource'];
        if (resource == 'User') return l.errorAccountNotFound;
        return l.errorResourceNotFound;

      case AppErrorCode.authTokenInvalid:
        return l.errorTokenInvalid;

      case AppErrorCode.authOtpInvalid:
        return l.errorOtpInvalid;

      case AppErrorCode.unknown:
        return l.errorGeneral;

      case AppErrorCode.systemOverloaded:
        // Live wait time, not the value at the moment of the error.
        final seconds = ServerOverload.instance.remainingSeconds;
        return seconds > 0
            ? l.errorSystemOverloadedWithTime(seconds.toString())
            : l.errorSystemOverloaded;

      case AppErrorCode.authLoginLocked:
        final retryAfter = error.details?['retryAfter'];
        if (retryAfter != null) {
          return l.errorLoginLockedWithTime(retryAfter.toString());
        }
        return l.errorLoginLocked;

      case AppErrorCode.validationError:
        return l.errorValidation;

      case AppErrorCode.authAccountLocked:
        return l.errorAccountLocked;

      case AppErrorCode.resourceAlreadyExists:
        final field = error.details?['field'] as String?;
        if (field == 'email') return l.errorEmailAlreadyExists;
        if (field == 'phone') return l.errorPhoneAlreadyExists;
        return l.errorResourceAlreadyExists;

      case AppErrorCode.badRequestPasswordUnchanged:
        return l.errorPasswordUnchanged;

      case AppErrorCode.badRequestSameEmail:
        return l.errorSameEmail;

      case AppErrorCode.badRequestSamePhone:
        return l.errorSamePhone;

      case AppErrorCode.authInvalidPassword:
        return l.errorIncorrectPassword;

      case AppErrorCode.rateOtpLimitExceeded:
        final retryAfter = error.details?['retryAfter'];
        if (retryAfter != null) {
          return l.errorRateOtpLimitExceededWithTime(retryAfter.toString());
        }
        return l.errorRateOtpLimitExceeded;

      case AppErrorCode.uploadSizeExceeded:
        return l.errorUploadSizeExceeded;

      case AppErrorCode.unprocessableContent:
        return l.errorCartLimitReached;

      case AppErrorCode.participationNotEnteredToday:
        return l.errorParticipationNotEnteredToday;

      case AppErrorCode.scoreNotEnteredToday:
        return l.errorScoreNotEnteredToday;

      case AppErrorCode.eventNotActive:
        return l.errorEventNotActive;

      case AppErrorCode.rafflePrizeExhausted:
        return l.errorRafflePrizeExhausted;

      case AppErrorCode.rafflePoolEmpty:
        return l.errorRafflePoolEmpty;

      case AppErrorCode.raffleQrInvalid:
        return l.errorRaffleQrInvalid;

      case AppErrorCode.raffleNotApplicable:
        return l.errorRaffleNotApplicable;

      case AppErrorCode.raffleNotEnteredToday:
        return l.errorRaffleNotEnteredToday;

      case AppErrorCode.questNotVisible:
        return l.errorQuestNotVisible;

      case AppErrorCode.questQrInvalid:
        // Same copy as VALIDATION_FAILED on qrCode: not a scannable code.
        return l.errorInvalidQrCode;

      case AppErrorCode.questQrMismatch:
        return l.errorQuestQrMismatch;

      case AppErrorCode.validationFailed:
        // qrCode, phone and password are localized; others keep server text.
        final details = error.details;
        if (details != null && details.containsKey('qrCode')) {
          return l.errorInvalidQrCode;
        }
        if (details != null && details.containsKey('phone')) {
          return l.invalidMobile;
        }
        if (details != null &&
            (details.containsKey('password') ||
                details.containsKey('newPassword'))) {
          return l.errorPasswordRequirements;
        }
        if (details != null && details.isNotEmpty) {
          final messages = details.values
              .expand<String>(
                (v) => v is List ? v.map((e) => e.toString()) : [v.toString()],
              )
              .map((m) => m.trim())
              .where((m) => m.isNotEmpty)
              .toList();
          if (messages.isNotEmpty) return messages.join('\n');
        }
        return l.errorValidation;

      default:
        // Unmapped code: show the server's message when it has one.
        final serverMessage = error.message?.trim();
        if (serverMessage != null && serverMessage.isNotEmpty) {
          return serverMessage;
        }
        return l.errorGeneral;
    }
  }

  /// Message under an unavailable cart item (every reason maps to one text).
  static String mapCartItemUnavailable(
    String? reasonCode,
    BuildContext context,
  ) {
    final l = AppLocalizations.of(context)!;
    switch (reasonCode) {
      case AppErrorCode.ticketQuantityUnavailable:
      case AppErrorCode.unprocessableContent:
      default:
        return l.errorTicketNoLongerAvailable;
    }
  }

  /// Ticket transfer errors (flow-specific meanings of shared codes).
  static String mapTicketTransfer(AppError error, BuildContext context) {
    final l = AppLocalizations.of(context)!;
    switch (error.code) {
      case AppErrorCode.resourceConflict:
        return l.errorTicketAlreadyTransferred;

      case AppErrorCode.resourceNotFound:
        if (error.details?['resource'] == 'Recipient') {
          return l.errorRecipientNotFound;
        }
        return l.errorResourceNotFound;

      default:
        return map(error, context);
    }
  }

  /// Ticket switch/upgrade errors. Codes aren't confirmed by the backend
  /// yet; this is a best-effort mapping.
  static String mapTicketSwitch(AppError error, BuildContext context) {
    final l = AppLocalizations.of(context)!;
    switch (error.code) {
      case AppErrorCode.resourceConflict:
        return l.errorTicketSwitchConflict;

      case AppErrorCode.resourceNotFound:
        final resource = error.details?['resource'];
        if (resource == 'Ticket' || resource == 'TargetTicket') {
          return l.errorTicketSwitchTargetUnavailable;
        }
        return l.errorResourceNotFound;

      case AppErrorCode.unprocessableContent:
        return l.errorTicketSwitchTargetUnavailable;

      default:
        return map(error, context);
    }
  }
}
