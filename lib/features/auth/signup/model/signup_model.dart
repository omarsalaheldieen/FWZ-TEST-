class SignUpUiModel {
  final String signUpForFree;
  final String createAccount;
  final String userName;
  final String userNameHint;
  final String email;
  final String emailHint;
  final String mobileNumber;
  final String signUp;
  final String signIn;
  final String alreadyHaveAccount;
  final String signUpWithGoogle;

  const SignUpUiModel({
    required this.signUpForFree,
    required this.createAccount,
    required this.userName,
    required this.userNameHint,
    required this.email,
    required this.emailHint,
    required this.mobileNumber,
    required this.signUp,
    required this.signIn,
    required this.alreadyHaveAccount,
    required this.signUpWithGoogle,
  });
}

class SignUpModel {
  String? userName;
  String? email;
  String? whatsapp;
  String? method;
  int? otpExpiresIn;
  String? transactionalToken;

  /// Selected verification method.
  String? selectedVerificationMethod; // "email" or "phone"

  SignUpModel();

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'email': email,
      'whatsapp': whatsapp,
      'selectedVerificationMethod': selectedVerificationMethod,
    };
  }

  SignUpModel.fromJson(Map<String, dynamic> json) {
    userName = json['userName'];
    email = json['email'];
    whatsapp = json['whatsapp'];
    selectedVerificationMethod = json['selectedVerificationMethod'];
  }
}
