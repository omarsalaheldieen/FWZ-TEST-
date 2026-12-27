import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/app_theme_controller.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/data/models/theme/event_theme_model.dart';
import 'package:material_ui/material_ui.dart';

/// The colours every event screen reads: the backend theme's `colors.light`
/// or `colors.dark`, one field per token. Read with `context.eventColors`
/// (`eventMediaColors` on artwork).
@immutable
class EventPalette {
  const EventPalette({
    required this.isDark,
    required this.bgCanvas,
    required this.bgOverlay,
    required this.bgSurface,
    required this.bgSurfaceRaised,
    required this.bgSurfaceSunken,
    required this.bgPrimarySubtle,
    required this.bgSecondarySubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.textInverse,
    required this.textOnStatus,
    required this.textOnSecondary,
    required this.textOnPrimary,
    required this.textOnCta,
    required this.textAccent,
    required this.textAccentSecondary,
    required this.actionPrimaryBg,
    required this.actionPrimaryHover,
    required this.actionPrimaryPressed,
    required this.actionPrimaryBorder,
    required this.actionSecondaryBg,
    required this.actionSecondaryFg,
    required this.actionSecondaryBorder,
    required this.actionCtaBg,
    required this.actionCtaHover,
    required this.actionCtaPressed,
    required this.actionCtaBorder,
    required this.actionDisabledBg,
    required this.borderDefault,
    required this.borderSubtle,
    required this.borderStrong,
    required this.borderFocus,
    required this.stateHover,
    required this.statePressed,
    required this.statusSuccessFg,
    required this.statusSuccessBg,
    required this.statusSuccessBorder,
    required this.statusDangerFg,
    required this.statusDangerBg,
    required this.statusDangerBorder,
    required this.statusWarningFg,
    required this.statusWarningBg,
    required this.statusWarningBorder,
    required this.statusInfoFg,
    required this.statusInfoBg,
    required this.statusInfoBorder,
    required this.logoBrand,
    required this.logoBrandSecondary,
  });

  final bool isDark;

  // Backgrounds
  /// Page background.
  final Color bgCanvas;

  /// Dim layer behind sheets and dialogs.
  final Color bgOverlay;

  /// Cards, sections, inputs.
  final Color bgSurface;

  /// Elements raised on a card: ticket cards, chips, tracks, handles.
  final Color bgSurfaceRaised;

  /// Deepest layer: full-screen camera, paid-but-unconfirmed outcome.
  final Color bgSurfaceSunken;

  /// Primary-tinted fill (icon tiles, discount pills).
  final Color bgPrimarySubtle;

  /// Secondary-tinted fill (step icons, pills).
  final Color bgSecondarySubtle;

  // Text
  final Color textPrimary;
  final Color textSecondary;

  /// Placeholders, units, meta text.
  final Color textTertiary;
  final Color textDisabled;

  /// Text on [textSecondary] fills (the Draw result).
  final Color textInverse;

  /// Text and icons on `status*Fg` fills (early bird, hot, win / lose,
  /// status buttons, podium 3).
  final Color textOnStatus;

  /// Text and icons on [actionSecondaryFg] / [textAccentSecondary] fills
  /// (discount badge, most popular, podium 2).
  final Color textOnSecondary;

  /// Text and icons on [actionPrimaryBg].
  final Color textOnPrimary;

  /// Text and icons on [actionCtaBg].
  final Color textOnCta;

  /// Accent as text: prices, scores, "See all", the selected tab.
  final Color textAccent;

  /// Sent by the backend; Figma's mobile screens don't use it (they use
  /// [actionSecondaryFg] for the secondary accent).
  final Color textAccentSecondary;

  // Actions
  /// Main brand fill: selected states, badges, progress, brand glyphs.
  final Color actionPrimaryBg;
  final Color actionPrimaryHover;
  final Color actionPrimaryPressed;
  final Color actionPrimaryBorder;

  /// Secondary action fill; mobile screens use [stateHover] instead.
  final Color actionSecondaryBg;
  final Color actionSecondaryFg;
  final Color actionSecondaryBorder;

  /// Main call-to-action button.
  final Color actionCtaBg;
  final Color actionCtaHover;
  final Color actionCtaPressed;
  final Color actionCtaBorder;
  final Color actionDisabledBg;

  // Borders and states
  final Color borderDefault;
  final Color borderSubtle;

  /// Back / close buttons, fields, raised cards.
  final Color borderStrong;

  /// Outline of selected and highlighted elements.
  final Color borderFocus;
  final Color stateHover;
  final Color statePressed;

  // Status
  final Color statusSuccessFg;
  final Color statusSuccessBg;
  final Color statusSuccessBorder;
  final Color statusDangerFg;
  final Color statusDangerBg;
  final Color statusDangerBorder;
  final Color statusWarningFg;
  final Color statusWarningBg;
  final Color statusWarningBorder;
  final Color statusInfoFg;
  final Color statusInfoBg;
  final Color statusInfoBorder;

  // Logo
  final Color logoBrand;
  final Color logoBrandSecondary;

  /// Two-tone backdrop (top → bottom) behind raffle, prize and quest
  /// artwork. Always opaque.
  List<Color> get artGradient => [
    Color.alphaBlend(bgSurfaceRaised, bgCanvas),
    Color.alphaBlend(bgSurface, bgCanvas),
  ];

  /// Bottom bar and system navigation bar (Figma `media/art/navy-950`).
  Color get navBar => MediaColors.navy950;

  /// Figma `effect/primary-glow-strong`: glow under primary buttons and FABs.
  Color get primaryGlow => actionPrimaryBg.withValues(alpha: 0.45);

  /// Figma `effect/secondary-glow-strong`: glow under the hero banner.
  Color get secondaryGlow => actionSecondaryFg.withValues(alpha: 0.30);

  /// Shimmer base: [bgSurface] flattened on the page, so the sweep doesn't
  /// show the page through it.
  Color get shimmerBase => Color.alphaBlend(bgSurface, bgCanvas);

  /// Shimmer sweep: [bgSurfaceRaised] flattened on the page.
  Color get shimmerHighlight => Color.alphaBlend(bgSurfaceRaised, bgCanvas);

  /// Banner countdown digit colours: days, hours, minutes, seconds.
  List<Color> get countdownDigits => [
    textAccent,
    textAccent,
    textAccent,
    textAccent,
  ];

  /// Palette from a theme's `colors.light` / `colors.dark` map; a missing
  /// or unreadable token keeps the [fallback] value.
  factory EventPalette.fromJson(
    Map<String, dynamic>? json, {
    required EventPalette fallback,
  }) {
    Color c(String key, Color orElse) =>
        parseCssHexColor(json?[key] as String?) ?? orElse;
    final f = fallback;
    return EventPalette(
      isDark: f.isDark,
      bgCanvas: c('bgCanvas', f.bgCanvas),
      bgOverlay: c('bgOverlay', f.bgOverlay),
      bgSurface: c('bgSurface', f.bgSurface),
      bgSurfaceRaised: c('bgSurfaceRaised', f.bgSurfaceRaised),
      bgSurfaceSunken: c('bgSurfaceSunken', f.bgSurfaceSunken),
      bgPrimarySubtle: c('bgPrimarySubtle', f.bgPrimarySubtle),
      bgSecondarySubtle: c('bgSecondarySubtle', f.bgSecondarySubtle),
      textPrimary: c('textPrimary', f.textPrimary),
      textSecondary: c('textSecondary', f.textSecondary),
      textTertiary: c('textTertiary', f.textTertiary),
      textDisabled: c('textDisabled', f.textDisabled),
      textInverse: c('textInverse', f.textInverse),
      textOnStatus: c('textOnStatus', f.textOnStatus),
      textOnSecondary: c('textOnSecondary', f.textOnSecondary),
      textOnPrimary: c('textOnPrimary', f.textOnPrimary),
      textOnCta: c('textOnCta', f.textOnCta),
      textAccent: c('textAccent', f.textAccent),
      textAccentSecondary: c('textAccentSecondary', f.textAccentSecondary),
      actionPrimaryBg: c('actionPrimaryBg', f.actionPrimaryBg),
      actionPrimaryHover: c('actionPrimaryHover', f.actionPrimaryHover),
      actionPrimaryPressed: c('actionPrimaryPressed', f.actionPrimaryPressed),
      actionPrimaryBorder: c('actionPrimaryBorder', f.actionPrimaryBorder),
      actionSecondaryBg: c('actionSecondaryBg', f.actionSecondaryBg),
      actionSecondaryFg: c('actionSecondaryFg', f.actionSecondaryFg),
      actionSecondaryBorder: c(
        'actionSecondaryBorder',
        f.actionSecondaryBorder,
      ),
      actionCtaBg: c('actionCtaBg', f.actionCtaBg),
      actionCtaHover: c('actionCtaHover', f.actionCtaHover),
      actionCtaPressed: c('actionCtaPressed', f.actionCtaPressed),
      actionCtaBorder: c('actionCtaBorder', f.actionCtaBorder),
      actionDisabledBg: c('actionDisabledBg', f.actionDisabledBg),
      borderDefault: c('borderDefault', f.borderDefault),
      borderSubtle: c('borderSubtle', f.borderSubtle),
      borderStrong: c('borderStrong', f.borderStrong),
      borderFocus: c('borderFocus', f.borderFocus),
      stateHover: c('stateHover', f.stateHover),
      statePressed: c('statePressed', f.statePressed),
      statusSuccessFg: c('statusSuccessFg', f.statusSuccessFg),
      statusSuccessBg: c('statusSuccessBg', f.statusSuccessBg),
      statusSuccessBorder: c('statusSuccessBorder', f.statusSuccessBorder),
      statusDangerFg: c('statusDangerFg', f.statusDangerFg),
      statusDangerBg: c('statusDangerBg', f.statusDangerBg),
      statusDangerBorder: c('statusDangerBorder', f.statusDangerBorder),
      statusWarningFg: c('statusWarningFg', f.statusWarningFg),
      statusWarningBg: c('statusWarningBg', f.statusWarningBg),
      statusWarningBorder: c('statusWarningBorder', f.statusWarningBorder),
      statusInfoFg: c('statusInfoFg', f.statusInfoFg),
      statusInfoBg: c('statusInfoBg', f.statusInfoBg),
      statusInfoBorder: c('statusInfoBorder', f.statusInfoBorder),
      logoBrand: c('logoBrand', f.logoBrand),
      logoBrandSecondary: c('logoBrandSecondary', f.logoBrandSecondary),
    );
  }

  /// Default dark palette (ESS) for events with no theme yet and for
  /// tokens a theme leaves out.
  static const fallbackDark = EventPalette(
    isDark: true,
    bgCanvas: Color(0xFF130032),
    bgOverlay: Color(0x99000000),
    bgSurface: Color(0xFF221541),
    bgSurfaceRaised: Color(0xFF362D53),
    bgSurfaceSunken: Color(0xFF130032),
    bgPrimarySubtle: Color(0xFF1F260C),
    bgSecondarySubtle: Color(0xFF400488),
    textPrimary: Color(0xFFF7F7F7),
    textSecondary: Color(0xFFC9C8D0),
    textTertiary: Color(0xFFB0AEBA),
    textDisabled: Color(0xFF635E79),
    textInverse: Color(0xFF130032),
    textOnStatus: Color(0xFF130032),
    textOnSecondary: Color(0xFF130032),
    textOnPrimary: Color(0xFF130032),
    textOnCta: Color(0xFF130032),
    textAccent: Color(0xFFD2FF00),
    textAccentSecondary: Color(0xFFAF98FF),
    actionPrimaryBg: Color(0xFFD2FF00),
    actionPrimaryHover: Color(0xFFD2FF00),
    actionPrimaryPressed: Color(0xFFD2FF00),
    actionPrimaryBorder: Color(0xFFD2FF00),
    actionSecondaryBg: Color(0x0FFFFFFF),
    actionSecondaryFg: Color(0xFFAF98FF),
    actionSecondaryBorder: Color(0xFFAF98FF),
    actionCtaBg: Color(0xFFD2FF00),
    actionCtaHover: Color(0xFFD2FF00),
    actionCtaPressed: Color(0xFFD2FF00),
    actionCtaBorder: Color(0xFFD2FF00),
    actionDisabledBg: Color(0xFF4C4566),
    borderDefault: Color(0xFF4C4566),
    borderSubtle: Color(0xFF362D53),
    borderStrong: Color(0xFF7B788D),
    borderFocus: Color(0xFF96B33B),
    stateHover: Color(0x0FFFFFFF),
    statePressed: Color(0x1AFFFFFF),
    statusSuccessFg: Color(0xFF47BD95),
    statusSuccessBg: Color(0xFF002A1D),
    statusSuccessBorder: Color(0xFF00563F),
    statusDangerFg: Color(0xFFFF7881),
    statusDangerBg: Color(0xFF49000F),
    statusDangerBorder: Color(0xFF900026),
    statusWarningFg: Color(0xFFE7A226),
    statusWarningBg: Color(0xFF331F00),
    statusWarningBorder: Color(0xFF684500),
    statusInfoFg: Color(0xFF73AEE6),
    statusInfoBg: Color(0xFF002543),
    statusInfoBorder: Color(0xFF004F85),
    logoBrand: Color(0xFFD2FF00),
    logoBrandSecondary: Color(0xFFFF0074),
  );

  /// Default light palette (ESS).
  static const fallbackLight = EventPalette(
    isDark: false,
    bgCanvas: Color(0xFFF7F7F7),
    bgOverlay: Color(0x800B0D17),
    bgSurface: Color(0xFFFFFFFF),
    bgSurfaceRaised: Color(0xFFFFFFFF),
    bgSurfaceSunken: Color(0xFFECEBF1),
    bgPrimarySubtle: Color(0xFFEFFED1),
    bgSecondarySubtle: Color(0xFFECE9FF),
    textPrimary: Color(0xFF130032),
    textSecondary: Color(0xFF4C4566),
    textTertiary: Color(0xFF635E79),
    textDisabled: Color(0xFF9492A2),
    textInverse: Color(0xFFF7F7F7),
    textOnStatus: Color(0xFFFFFFFF),
    textOnSecondary: Color(0xFFFFFFFF),
    textOnPrimary: Color(0xFF130032),
    textOnCta: Color(0xFF130032),
    textAccent: Color(0xFF54680A),
    textAccentSecondary: Color(0xFF7135D8),
    actionPrimaryBg: Color(0xFFC2EC00),
    actionPrimaryHover: Color(0xFFC2EC00),
    actionPrimaryPressed: Color(0xFFC2EC00),
    actionPrimaryBorder: Color(0xFF698003),
    actionSecondaryBg: Color(0x0A0B0D17),
    actionSecondaryFg: Color(0xFF7135D8),
    actionSecondaryBorder: Color(0xFF7135D8),
    actionCtaBg: Color(0xFFC2EC00),
    actionCtaHover: Color(0xFFC2EC00),
    actionCtaPressed: Color(0xFFC2EC00),
    actionCtaBorder: Color(0xFF698003),
    actionDisabledBg: Color(0xFFECEBF1),
    borderDefault: Color(0xFFB0AEBA),
    borderSubtle: Color(0xFFC9C8D0),
    borderStrong: Color(0xFF7B788D),
    borderFocus: Color(0xFF698003),
    stateHover: Color(0x0A0B0D17),
    statePressed: Color(0x140B0D17),
    statusSuccessFg: Color(0xFF007052),
    statusSuccessBg: Color(0xFFE1FFF2),
    statusSuccessBorder: Color(0xFF96EECB),
    statusDangerFg: Color(0xFFB70935),
    statusDangerBg: Color(0xFFFFF4F4),
    statusDangerBorder: Color(0xFFFFCBCC),
    statusWarningFg: Color(0xFF875A00),
    statusWarningBg: Color(0xFFFFF6E9),
    statusWarningBorder: Color(0xFFFFD69D),
    statusInfoFg: Color(0xFF0067AB),
    statusInfoBg: Color(0xFFF1F8FF),
    statusInfoBorder: Color(0xFFBDDEFF),
    logoBrand: Color(0xFF130032),
    logoBrandSecondary: Color(0xFFFF0074),
  );

  /// Palette of the event theme around [context] (its `AppThemeScope`, or
  /// the theme `AppThemeController` picked for the screen).
  static EventPalette of(BuildContext context) {
    final theme = Theme.of(context);
    return _themeAt(theme).paletteFor(theme.brightness);
  }

  /// The always-dark variant of the palette around [context], for content
  /// on photos, banners and artwork that stays dark in both modes.
  static EventPalette mediaOf(BuildContext context) =>
      _themeAt(Theme.of(context)).dark;

  static EventThemeModel _themeAt(ThemeData theme) =>
      theme.extension<EventThemeExtension>()?.theme ??
      AppThemeController.instance.value.eventTheme ??
      EventThemeModel.fallback;
}

/// Fixed colours for content on photos and artwork; the same in every
/// theme and mode.
abstract final class MediaColors {
  /// Text and icons on photos.
  static const text = Color(0xFFFFFFFF);

  /// Secondary text on photos (white 70%).
  static const text70 = Color(0xB3FFFFFF);

  /// Pill / chip fill behind text on photos (72%).
  static const scrim72 = Color(0xB80B0D17);

  /// Bottom of the gradient scrim over photos (90%).
  static const scrim90 = Color(0xE60B0D17);

  /// Light wash over photos and video stills (`media/scrim-30`).
  static const scrim30 = Color(0x4D0B0D17);

  /// Bottom bar and artwork backdrop (`media/art/navy-950`).
  static const navy950 = Color(0xFF050A18);
}

/// Fixed shadow colours from Figma `shadow/*`.
abstract final class ShadowColors {
  static const card = Color(0x52000000);
  static const sheet = Color(0x80000000);
  static const popover = Color(0x80000000);
  static const nav = Color(0x66000000);
}

/// Fixed colours from Figma `static/*`; the same in every theme and mode.
abstract final class StaticColors {
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
}

extension EventPaletteContext on BuildContext {
  /// Colours of the open event's theme in the user's mode
  /// ([EventPalette.of]).
  EventPalette get eventColors => EventPalette.of(this);

  /// The open event's always-dark colours, for content on photos, banners
  /// and artwork ([EventPalette.mediaOf]).
  EventPalette get eventMediaColors => EventPalette.mediaOf(this);
}

extension EventColorOr on BuildContext {
  /// [token] of the open event's palette on event screens; [fwz] on FWZ
  /// screens, where shared widgets keep their FWZ colour.
  Color eventColorOr(
    Color Function(EventPalette p) token, {
    required Color Function() fwz,
  }) {
    final onFwz =
        Theme.of(this).extension<AppThemeColors>()?.isFwz ??
        AppThemeController.instance.value.isFwz;
    return onFwz ? fwz() : token(eventColors);
  }
}
