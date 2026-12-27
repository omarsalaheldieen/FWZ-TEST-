import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

enum PasswordStrengthLevel { none, easy, weak, medium, strong, veryStrong }

/// New-password rules and strength score shared by create, reset and
/// change password: one point per rule plus one when the confirmation
/// matches. Every rule must be met to submit.
mixin PasswordStrengthMixin on ChangeNotifier {
  PasswordStrengthLevel level = PasswordStrengthLevel.none;
  bool hasMinLength = false;
  bool hasUppercase = false;
  bool hasLowercase = false;
  bool hasNumber = false;

  /// Re-scores [password] against [confirmation]; the caller notifies.
  @protected
  void scorePassword(String password, String confirmation) {
    if (password.isEmpty) {
      level = PasswordStrengthLevel.none;
      hasMinLength = false;
      hasUppercase = false;
      hasLowercase = false;
      hasNumber = false;
      return;
    }

    hasMinLength = password.length >= 8;
    hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
    hasLowercase = RegExp(r'[a-z]').hasMatch(password);
    hasNumber = RegExp(r'[0-9]').hasMatch(password);

    var score = 0;
    if (hasMinLength) score++;
    if (hasUppercase) score++;
    if (hasLowercase) score++;
    if (hasNumber) score++;
    if (confirmation.isNotEmpty && confirmation == password) score++;

    // A typed password that meets no rule is the weakest, not empty
    level = PasswordStrengthLevel.values[score.clamp(1, 5)];
  }

  /// All four rules met; the backend rejects a password missing any of them.
  bool get isStrongEnough =>
      hasMinLength && hasUppercase && hasLowercase && hasNumber;

  int get strengthBars => level.index;

  String localizedStrength(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    switch (level) {
      case PasswordStrengthLevel.none:
        return l.passwordStrengthNone;
      case PasswordStrengthLevel.easy:
        return l.passwordStrengthEasy;
      case PasswordStrengthLevel.weak:
        return l.passwordStrengthWeak;
      case PasswordStrengthLevel.medium:
        return l.passwordStrengthMedium;
      case PasswordStrengthLevel.strong:
        return l.passwordStrengthStrong;
      case PasswordStrengthLevel.veryStrong:
        return l.passwordStrengthVeryStrong;
    }
  }

  Color strengthColor(BuildContext context) {
    switch (level) {
      case PasswordStrengthLevel.none:
        return context.eventColorOr(
          (p) => p.textTertiary,
          fwz: () => Theme.of(context).colorScheme.onSecondaryContainer,
        );
      case PasswordStrengthLevel.easy:
        return context.eventColorOr(
          (p) => p.statusDangerFg,
          fwz: () => Colors.red,
        );
      case PasswordStrengthLevel.weak:
        return context.eventColorOr(
          (p) => p.actionPrimaryBg,
          fwz: () => Colors.orange,
        );
      case PasswordStrengthLevel.medium:
        return context.eventColorOr(
          (p) => p.statusWarningFg,
          fwz: () => Colors.amber,
        );
      case PasswordStrengthLevel.strong:
      case PasswordStrengthLevel.veryStrong:
        return context.eventColorOr(
          (p) => p.statusSuccessFg,
          fwz: () => Theme.of(context).colorScheme.primary,
        );
    }
  }

  /// [strengthColor] for the level text; Weak reads in the accent text
  /// colour on event themes.
  Color strengthLabelColor(BuildContext context) =>
      level == PasswordStrengthLevel.weak
      ? context.eventColorOr(
          (p) => p.textAccent,
          fwz: () => strengthColor(context),
        )
      : strengthColor(context);
}
