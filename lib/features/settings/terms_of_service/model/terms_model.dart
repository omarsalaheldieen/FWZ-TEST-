class TermsUiModel {
  final String pageTitle;
  final String lastUpdated;
  final String lastUpdatedDate;
  final List<TermsSection> sections;

  TermsUiModel({
    required this.pageTitle,
    required this.lastUpdated,
    required this.lastUpdatedDate,
    required this.sections,
  });
}

class TermsSection {
  final String title;
  final String body;

  TermsSection({required this.title, required this.body});
}
