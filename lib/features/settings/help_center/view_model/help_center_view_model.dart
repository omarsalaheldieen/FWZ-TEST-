import 'package:fwz/core/services/contact_service.dart';
import 'package:fwz/features/settings/help_center/model/help_center_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Help Center content, quick actions and FAQ expansion (one open at a time).
class HelpCenterViewModel extends ChangeNotifier {
  final ContactService _contactService = ContactService();

  int? expandedIndex;

  void toggleFaq(int index) {
    expandedIndex = expandedIndex == index ? null : index;
    notifyListeners();
  }

  /// Opens the channel through ContactService, like ContactUsViewModel.
  Future<void> handleQuickAction(String type) async {
    switch (type) {
      case 'chat':
        await _contactService.openLiveChat();
        break;
      case 'email':
        await _contactService.sendEmail();
        break;
      case 'discord':
        await _contactService.openDiscord();
        break;
    }
  }

  HelpCenterUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return HelpCenterUiModel(
      pageTitle: l.helpCenter,
      searchHint: l.searchHelpHint,
      quickActions: l.quickActions,
      faqTitle: l.faqTitle,
      actions: [
        QuickActionModel(
          title: l.liveChat,
          description: l.chatWithSupport,
          type: 'chat',
        ),
        QuickActionModel(
          title: l.emailSupport,
          description: l.emailSupportDesc,
          type: 'email',
        ),
        QuickActionModel(
          title: l.contactUsDiscord,
          description: l.contactUsDiscordDesc,
          type: 'discord',
        ),
      ],
      faqs: [
        FaqItemModel(
          question: l.faqCreateAccountQ,
          answer: l.faqCreateAccountA,
        ),
        FaqItemModel(
          question: l.faqVerifyAccountQ,
          answer: l.faqVerifyAccountA,
        ),
      ],
    );
  }
}
