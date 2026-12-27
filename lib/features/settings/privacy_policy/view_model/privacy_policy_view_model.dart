import 'package:fwz/features/settings/privacy_policy/model/privacy_policy_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the Privacy Policy content from the 15 privacySection* ARB keys.
class PrivacyPolicyViewModel {
  PrivacyPolicyUiModel getUiModel(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return PrivacyPolicyUiModel(
      pageTitle: l.privacyPolicyTitle,
      lastUpdated: l.privacyLastUpdated,
      lastUpdatedDate: l.privacyLastUpdatedDate,
      sections: [
        PrivacyPolicySection(
          title: l.privacySection1Title,
          body: l.privacySection1Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection2Title,
          body: l.privacySection2Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection3Title,
          body: l.privacySection3Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection4Title,
          body: l.privacySection4Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection5Title,
          body: l.privacySection5Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection6Title,
          body: l.privacySection6Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection7Title,
          body: l.privacySection7Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection8Title,
          body: l.privacySection8Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection9Title,
          body: l.privacySection9Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection10Title,
          body: l.privacySection10Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection11Title,
          body: l.privacySection11Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection12Title,
          body: l.privacySection12Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection13Title,
          body: l.privacySection13Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection14Title,
          body: l.privacySection14Body,
        ),
        PrivacyPolicySection(
          title: l.privacySection15Title,
          body: l.privacySection15Body,
        ),
      ],
    );
  }
}
