import 'package:flutter/widgets.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:fwz/l10n/app_localizations.dart';

/// Strings for code that has no BuildContext (providers, view models,
/// models). Uses the saved app language, the same one LocaleProvider loads,
/// and falls back to English.
AppLocalizations appL10n() {
  try {
    final code = AppStorage.getLanguageCode() ?? 'en';
    return lookupAppLocalizations(Locale(code));
  } catch (_) {
    return lookupAppLocalizations(const Locale('en'));
  }
}
