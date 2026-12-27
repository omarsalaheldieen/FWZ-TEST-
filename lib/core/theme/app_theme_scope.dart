import 'package:fwz/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Applies one of the app's themes to [child] and everything it opens in
/// place (tabs, sheets, dialogs). Full-screen routes use the controller.
/// An event theme with one mode uses that mode; otherwise the surrounding
/// brightness (the user's setting) applies.
class AppThemeScope extends StatelessWidget {
  final AppThemeChoice theme;
  final Widget child;

  const AppThemeScope({super.key, required this.theme, required this.child});

  @override
  Widget build(BuildContext context) {
    final data = AppTheme.of(
      theme,
      theme.fixedBrightness ?? Theme.of(context).brightness,
      Localizations.localeOf(context).languageCode,
    );
    return AnimatedTheme(data: data, child: child);
  }
}
