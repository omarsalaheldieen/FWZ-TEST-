class CreatePasswordModel {
  final String email;

  CreatePasswordModel({required this.email});
}

class CreatePasswordUiModel {
  final String title;
  final String subtitle;
  final String newPassword;
  final String confirmPassword;
  final String enterNewPassword;
  final String confirmNewPassword;
  final String passwordStrength;
  final String minCharacters;
  final String oneUppercase;
  final String oneLowercase;
  final String oneNumber;
  final String passwordsMatch;
  final String createAccount;

  CreatePasswordUiModel({
    required this.title,
    required this.subtitle,
    required this.newPassword,
    required this.confirmPassword,
    required this.enterNewPassword,
    required this.confirmNewPassword,
    required this.passwordStrength,
    required this.minCharacters,
    required this.oneUppercase,
    required this.oneLowercase,
    required this.oneNumber,
    required this.passwordsMatch,
    required this.createAccount,
  });
}
