class ResetPasswordModel {
  final bool isEmailSelected;
  final String email;
  final String mobile;

  ResetPasswordModel({
    this.isEmailSelected = true,
    this.email = '',
    this.mobile = '',
  });

  ResetPasswordModel copyWith({
    bool? isEmailSelected,
    String? email,
    String? mobile,
  }) {
    return ResetPasswordModel(
      isEmailSelected: isEmailSelected ?? this.isEmailSelected,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
    );
  }
}

class ResetPasswordUiModel {
  final String title;
  final String description;
  final String emailTab;
  final String mobileTab;
  final String emailLabel;
  final String emailHint;
  final String mobileLabel;
  final String mobileHint;
  final String sendCode;
  final String rememberPassword;
  final String backToLogin;
  final String needHelp;
  final String contactSupport;

  ResetPasswordUiModel({
    required this.title,
    required this.description,
    required this.emailTab,
    required this.mobileTab,
    required this.emailLabel,
    required this.emailHint,
    required this.mobileLabel,
    required this.mobileHint,
    required this.sendCode,
    required this.rememberPassword,
    required this.backToLogin,
    required this.needHelp,
    required this.contactSupport,
  });
}
