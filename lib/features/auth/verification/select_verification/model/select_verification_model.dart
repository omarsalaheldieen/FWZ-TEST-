enum VerificationType { email, whatsapp }

class VerificationMethodModel {
  final VerificationType type;
  final String title;
  final String value;
  bool isSelected;

  VerificationMethodModel({
    required this.type,
    required this.title,
    required this.value,
    this.isSelected = false,
  });
}

class VerificationUiModel {
  final String verificationCode;
  final String verificationSubtitle;
  final String send;
  final String needHelp;
  final String contactSupport;
  final String email;
  final String mobileNumber;

  VerificationUiModel({
    required this.verificationCode,
    required this.verificationSubtitle,
    required this.send,
    required this.needHelp,
    required this.contactSupport,
    required this.email,
    required this.mobileNumber,
  });
}
