class LoginUiModel {
  final String welcomeBack;
  final String loginToYourAccount;
  final String loginIdentifier;
  final String loginIdentifierHint;
  final String password;
  final String passwordHint;
  final String signUp;
  final String signIn;
  final String didntHaveAccount;
  final String rememberMe;
  final String forgetPassword;

  const LoginUiModel({
    required this.welcomeBack,
    required this.loginToYourAccount,
    required this.loginIdentifier,
    required this.loginIdentifierHint,
    required this.password,
    required this.passwordHint,
    required this.signUp,
    required this.signIn,
    required this.didntHaveAccount,
    required this.rememberMe,
    required this.forgetPassword,
  });
}

class LoginModel {
  String? loginIdentifier;
  String? password;

  LoginModel();

  LoginModel.fromJson(Map<String, dynamic> json) {
    loginIdentifier = json['loginIdentifier'];
    password = json['password'];
  }
}
