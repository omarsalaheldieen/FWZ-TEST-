enum ContactType { email, phone }

/// Localized labels for the change-contact page.
class ChangeContactUiModel {
  final String pageTitle;
  final String emailTabLabel;
  final String phoneTabLabel;
  final String emailFieldLabel;
  final String emailFieldHint;
  final String phoneFieldLabel;
  final String phoneFieldHint;
  final String buttonLabel;
  final String currentEmailLabel;
  final String currentPhoneLabel;
  final String verifiedLabel;
  final String infoBannerText;
  final ContactType type;

  const ChangeContactUiModel({
    required this.pageTitle,
    required this.emailTabLabel,
    required this.phoneTabLabel,
    required this.emailFieldLabel,
    required this.emailFieldHint,
    required this.phoneFieldLabel,
    required this.phoneFieldHint,
    required this.buttonLabel,
    required this.currentEmailLabel,
    required this.currentPhoneLabel,
    required this.verifiedLabel,
    required this.infoBannerText,
    required this.type,
  });
}
