import 'package:fwz/features/settings/terms_of_service/model/terms_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class TermsViewModel {
  TermsUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return TermsUiModel(
      pageTitle: l.termsTitle,
      lastUpdated: l.termsLastUpdated,
      lastUpdatedDate: l.termsLastUpdatedDate,
      sections: [
        TermsSection(title: l.termsSection1Title, body: l.termsSection1Body),
        TermsSection(title: l.termsSection2Title, body: l.termsSection2Body),
        TermsSection(title: l.termsSection3Title, body: l.termsSection3Body),
        TermsSection(title: l.termsSection4Title, body: l.termsSection4Body),
        TermsSection(title: l.termsSection5Title, body: l.termsSection5Body),
        TermsSection(title: l.termsSection6Title, body: l.termsSection6Body),
        TermsSection(title: l.termsSection7Title, body: l.termsSection7Body),
        TermsSection(title: l.termsSection8Title, body: l.termsSection8Body),
        TermsSection(title: l.termsSection9Title, body: l.termsSection9Body),
        TermsSection(title: l.termsSection10Title, body: l.termsSection10Body),
        TermsSection(title: l.termsSection11Title, body: l.termsSection11Body),
        TermsSection(title: l.termsSection12Title, body: l.termsSection12Body),
        TermsSection(title: l.termsSection13Title, body: l.termsSection13Body),
        TermsSection(title: l.termsSection14Title, body: l.termsSection14Body),
        TermsSection(title: l.termsSection15Title, body: l.termsSection15Body),
      ],
    );
  }
}
