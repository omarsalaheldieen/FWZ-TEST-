class HelpCenterUiModel {
  final String pageTitle;
  final String searchHint; // Unused: the page has no search field
  final String quickActions;
  final String faqTitle;

  final List<QuickActionModel> actions;
  final List<FaqItemModel> faqs;

  HelpCenterUiModel({
    required this.pageTitle,
    required this.searchHint,
    required this.quickActions,
    required this.faqTitle,
    required this.actions,
    required this.faqs,
  });
}

class QuickActionModel {
  final String title;
  final String description;
  final String type;

  QuickActionModel({
    required this.title,
    required this.description,
    required this.type,
  });
}

class FaqItemModel {
  final String question;
  final String answer;

  FaqItemModel({required this.question, required this.answer});
}
