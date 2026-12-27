import 'package:fwz/core/theme/app_theme_controller.dart';
import 'package:fwz/core/theme/app_theme_type.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Named colour roles of the active theme, read with `context.appColors`;
/// use them in any widget that can appear in more than one theme.
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.themeType,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.card,
    required this.border,
    required this.borderStrong,
    required this.panel,
    required this.panelBorder,
    required this.tile,
    required this.tileBorder,
    required this.chip,
    required this.ink,
    required this.inkMuted,
    required this.hint,
    required this.accent,
    required this.onAccent,
    required this.brand,
    required this.highlight,
    required this.success,
    required this.successSoft,
    required this.info,
    required this.warning,
    required this.danger,
    required this.navBar,
    required this.navInk,
    required this.navShadow,
    required this.navActive,
    required this.navAction,
    required this.onNavAction,
    required this.sheetHandle,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  /// Which theme these colours belong to. Not named `type`: overriding
  /// [ThemeExtension.type] makes `extension<AppThemeColors>()` null.
  final AppThemeType themeType;

  /// Page background.
  final Color background;

  /// Cards, grouped lists, sheets.
  final Color surface;

  /// Elements raised on a surface (chips, nested cards).
  final Color surfaceRaised;

  /// Card and grouped-list fill on the page background (profile groups,
  /// account cards).
  final Color card;

  /// Hairlines and card outlines.
  final Color border;

  /// Outline of circular back buttons and outlined pills.
  final Color borderStrong;

  /// Section card on the page (grouped key/value rows, list cards).
  final Color panel;
  final Color panelBorder;

  /// Line item inside or beside a panel (order lines, order rows).
  final Color tile;
  final Color tileBorder;

  /// Small neutral pill (tier chip).
  final Color chip;

  /// Primary text and icons.
  final Color ink;

  /// Secondary text and line icons.
  final Color inkMuted;

  /// Hints, placeholders, decorative rings.
  final Color hint;

  /// Filled actions: buttons, QR button, count badges.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// Brand colour as text/tint: links, unread dots, totals (pink in FWZ,
  /// `textAccent` in event themes).
  final Color brand;

  /// Second brand colour (live tags, highlights).
  final Color highlight;

  /// Positive state text/icon, and its soft background.
  final Color success;
  final Color successSoft;

  /// Informational and warning states (text/icon; tint with alpha).
  final Color info;
  final Color warning;

  final Color danger;

  /// Bottom navigation bar background, base ink and shadow.
  final Color navBar;
  final Color navInk;
  final Color navShadow;

  /// Selected tab icon and label.
  final Color navActive;

  /// The centre QR button fill, and its icon.
  final Color navAction;
  final Color onNavAction;

  /// Drag handle on bottom sheets.
  final Color sheetHandle;

  /// Skeleton fill and the sweep that passes over it. Tuned to read on both
  /// the page background and cards of the theme.
  final Color shimmerBase;
  final Color shimmerHighlight;

  bool get isFwz => themeType == AppThemeType.fwz;

  /// Colours of [choice] for [brightness].
  static AppThemeColors of(AppThemeChoice choice, Brightness brightness) =>
      switch (choice.eventTheme) {
        null => FwzTheme.colors(brightness),
        EventThemeModel() => EventTheme.colors(brightness),
      };

  @override
  AppThemeColors copyWith({
    AppThemeType? themeType,
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? card,
    Color? border,
    Color? borderStrong,
    Color? panel,
    Color? panelBorder,
    Color? tile,
    Color? tileBorder,
    Color? chip,
    Color? ink,
    Color? inkMuted,
    Color? hint,
    Color? accent,
    Color? onAccent,
    Color? brand,
    Color? highlight,
    Color? success,
    Color? successSoft,
    Color? info,
    Color? warning,
    Color? danger,
    Color? navBar,
    Color? navInk,
    Color? navShadow,
    Color? navActive,
    Color? navAction,
    Color? onNavAction,
    Color? sheetHandle,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return AppThemeColors(
      themeType: themeType ?? this.themeType,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      card: card ?? this.card,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      panel: panel ?? this.panel,
      panelBorder: panelBorder ?? this.panelBorder,
      tile: tile ?? this.tile,
      tileBorder: tileBorder ?? this.tileBorder,
      chip: chip ?? this.chip,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      hint: hint ?? this.hint,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      brand: brand ?? this.brand,
      highlight: highlight ?? this.highlight,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      info: info ?? this.info,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      navBar: navBar ?? this.navBar,
      navInk: navInk ?? this.navInk,
      navShadow: navShadow ?? this.navShadow,
      navActive: navActive ?? this.navActive,
      navAction: navAction ?? this.navAction,
      onNavAction: onNavAction ?? this.onNavAction,
      sheetHandle: sheetHandle ?? this.sheetHandle,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  /// Blends colours while the theme animates (mode or theme switch).
  @override
  AppThemeColors lerp(covariant AppThemeColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppThemeColors(
      themeType: t < 0.5 ? themeType : other.themeType,
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceRaised: c(surfaceRaised, other.surfaceRaised),
      card: c(card, other.card),
      border: c(border, other.border),
      borderStrong: c(borderStrong, other.borderStrong),
      panel: c(panel, other.panel),
      panelBorder: c(panelBorder, other.panelBorder),
      tile: c(tile, other.tile),
      tileBorder: c(tileBorder, other.tileBorder),
      chip: c(chip, other.chip),
      ink: c(ink, other.ink),
      inkMuted: c(inkMuted, other.inkMuted),
      hint: c(hint, other.hint),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      brand: c(brand, other.brand),
      highlight: c(highlight, other.highlight),
      success: c(success, other.success),
      successSoft: c(successSoft, other.successSoft),
      info: c(info, other.info),
      warning: c(warning, other.warning),
      danger: c(danger, other.danger),
      navBar: c(navBar, other.navBar),
      navInk: c(navInk, other.navInk),
      navShadow: c(navShadow, other.navShadow),
      navActive: c(navActive, other.navActive),
      navAction: c(navAction, other.navAction),
      onNavAction: c(onNavAction, other.onNavAction),
      sheetHandle: c(sheetHandle, other.sheetHandle),
      shimmerBase: c(shimmerBase, other.shimmerBase),
      shimmerHighlight: c(shimmerHighlight, other.shimmerHighlight),
    );
  }
}

extension AppThemeColorsContext on BuildContext {
  /// Colour roles of the nearest Theme's [AppThemeColors], else the theme
  /// `AppThemeController` picked for the screen.
  AppThemeColors get appColors {
    final theme = Theme.of(this);
    return theme.extension<AppThemeColors>() ??
        AppThemeColors.of(AppThemeController.instance.value, theme.brightness);
  }
}
