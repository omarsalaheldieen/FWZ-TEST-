/// Privacy Policy page content (same shape as TermsUiModel).
class PrivacyPolicyUiModel {
  final String pageTitle;
  final String lastUpdated;
  final String lastUpdatedDate;
  final List<PrivacyPolicySection> sections;

  PrivacyPolicyUiModel({
    required this.pageTitle,
    required this.lastUpdated,
    required this.lastUpdatedDate,
    required this.sections,
  });
}

class PrivacyPolicySection {
  final String title;
  final String body;

  PrivacyPolicySection({required this.title, required this.body});
}
