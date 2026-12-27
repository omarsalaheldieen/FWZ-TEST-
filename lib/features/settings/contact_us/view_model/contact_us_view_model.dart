import 'package:fwz/core/services/contact_service.dart';
import 'package:fwz/features/settings/contact_us/model/contact_us_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Contact Us options and opening the chosen channel (one at a time).
class ContactUsViewModel extends ChangeNotifier {
  final ContactService _contactService = ContactService();

  bool _isLoading = false;
  ContactOptionType? _activeType;
  String? _error;

  bool get isLoading => _isLoading;
  ContactOptionType? get activeType => _activeType;
  String? get error => _error;

  ContactUsUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ContactUsUiModel(
      pageTitle: l.contactUsTitle,
      options: [
        ContactOptionModel(
          type: ContactOptionType.whatsapp,
          title: l.liveChat,
          subtitle: l.chatWithSupport,
        ),
        ContactOptionModel(
          type: ContactOptionType.email,
          title: l.contactUsSendEmail,
          subtitle: l.contactUsSendEmailDesc,
        ),
        ContactOptionModel(
          type: ContactOptionType.discord,
          title: l.contactUsDiscord,
          subtitle: l.contactUsDiscordDesc,
        ),
      ],
    );
  }

  Future<void> handleOption(
    ContactOptionType type,
    BuildContext context,
  ) async {
    if (_isLoading) return;
    _isLoading = true;
    _activeType = type;
    _error = null;
    notifyListeners();

    try {
      switch (type) {
        case ContactOptionType.email:
          await _contactService.sendEmail();
          break;
        case ContactOptionType.phone:
          await _contactService.makePhoneCall();
          break;
        case ContactOptionType.discord:
          await _contactService.openDiscord();
          break;
        case ContactOptionType.whatsapp:
          await _contactService.openLiveChat();
      }
    } catch (_) {
      _error = AppLocalizations.of(context)!.errorCouldNotOpen;
    } finally {
      _isLoading = false;
      _activeType = null;
      notifyListeners();
    }
  }
}
