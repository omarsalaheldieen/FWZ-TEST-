enum ContactOptionType { whatsapp, email, phone, discord }

/// One Contact Us option tile.
class ContactOptionModel {
  final ContactOptionType type;
  final String title;
  final String subtitle;

  const ContactOptionModel({
    required this.type,
    required this.title,
    required this.subtitle,
  });
}

/// Contact Us page title and options.
class ContactUsUiModel {
  final String pageTitle;
  final List<ContactOptionModel> options;

  const ContactUsUiModel({required this.pageTitle, required this.options});
}
