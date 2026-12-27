import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/theme/app_theme.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:material_ui/material_ui.dart';

/// FWZ theme: the platform experience (events home, More, QR, auth),
/// built only from [FwzColors] and [FwzPalette].
abstract final class FwzTheme {
  static ThemeData light(String languageCode) =>
      build(Brightness.light, languageCode);

  static ThemeData dark(String languageCode) =>
      build(Brightness.dark, languageCode);

  static ThemeData build(Brightness brightness, String languageCode) {
    final c = colors(brightness);
    return AppTheme.build(
      scheme: colorScheme(brightness),
      colors: c,
      languageCode: languageCode,
      bodyFamily: FwzText.body,
      titleLargeWeight: FontWeight.w800,
      navSelected: FwzColors.pink,
      navUnselected: c.hint,
      navBackground: c.navBar,
    );
  }

  static AppThemeColors colors(Brightness brightness) =>
      brightness == Brightness.dark ? _dark : _light;

  static const _dark = AppThemeColors(
    themeType: AppThemeType.fwz,
    background: FwzColors.deep,
    surface: FwzColors.plum,
    surfaceRaised: Color(0xFF3D2A63),
    card: FwzColors.plum,
    border: Color(0x1FFFFFFF), // ink 12%
    borderStrong: Color(0x4DFFFFFF), // ink 30%
    panel: Color(0x0FFFFFFF), // ink 6%
    panelBorder: Color(0x1FFFFFFF), // ink 12%
    tile: FwzColors.plum,
    tileBorder: Color(0x1AFFFFFF), // ink 10%
    chip: Color(0xFF3D2A63),
    ink: Colors.white,
    inkMuted: Color(0xFFC9C1D9),
    hint: Color(0xFFA299B2),
    accent: FwzColors.green,
    onAccent: FwzColors.deep,
    brand: FwzColors.pink,
    highlight: FwzColors.pink,
    success: FwzColors.green,
    successSoft: Color(0x260AE065), // green 15%
    info: Color(0xFF4A9BEA),
    warning: Color(0xFFF2B84B),
    danger: AppColors.error,
    // Bottom bar on the page background, pink tabs and QR button.
    navBar: FwzColors.deep,
    navInk: Colors.white,
    navShadow: Color(0x66000000), // black 40%
    navActive: FwzColors.pink,
    navAction: FwzColors.pink,
    onNavAction: Colors.black,
    sheetHandle: Color(0x33FFFFFF), // ink 20%
    // Lifted plum: reads on the deep page and on plum cards.
    shimmerBase: Color(0xFF3A2A5C),
    shimmerHighlight: Color(0xFF51407A),
  );

  static const _light = AppThemeColors(
    themeType: AppThemeType.fwz,
    background: Color(0xFFF5F3F9),
    surface: Colors.white,
    surfaceRaised: Color(0xFFE8E3F1),
    card: Colors.white,
    border: Color(0xFFE0DAEA),
    borderStrong: Color(0x4D201535), // deep 30%
    panel: Colors.white,
    panelBorder: Color(0xFFE0DAEA),
    tile: Colors.white,
    tileBorder: Color(0xFFE0DAEA),
    chip: Color(0xFFE8E3F1),
    ink: FwzColors.deep,
    inkMuted: Color(0xFF5E5470),
    hint: Color(0xFF8A809C),
    // Green fills keep deep ink; green as text uses greenDeep (scheme.primary).
    accent: FwzColors.green,
    onAccent: FwzColors.deep,
    // Deeper pink so small text stays legible on the light page.
    brand: Color(0xFFD10062),
    highlight: FwzColors.pink,
    success: FwzColors.greenDeep,
    successSoft: Color(0x260AE065), // green 15%
    info: Color(0xFF2763D8),
    warning: Color(0xFF8A5A00),
    danger: AppColors.error,
    navBar: Color(0xFFF5F3F9), // page background (FwzPalette.light.bg)
    navInk: FwzColors.deep,
    navShadow: Color(0x33201535), // deep 20%
    navActive: FwzColors.pink,
    navAction: FwzColors.pink,
    onNavAction: Colors.black,
    sheetHandle: Color(0x33201535), // deep 20%
    // Lavender skeleton on the #F5F3F9 page and white cards.
    shimmerBase: Color(0xFFE4DEEE),
    shimmerHighlight: Color(0xFFF6F3FA),
  );

  /// Same role convention as the event theme scheme, with FWZ values.
  static ColorScheme colorScheme(Brightness brightness) {
    final c = colors(brightness);
    final isDark = brightness == Brightness.dark;
    final base = isDark ? const ColorScheme.dark() : const ColorScheme.light();
    return base.copyWith(
      // Green that stays legible as text/icons on the page background.
      primary: isDark ? FwzColors.green : FwzColors.greenDeep,
      onSecondary: c.onAccent,
      secondary: FwzColors.pink,
      onPrimary: c.ink,
      error: c.danger,
      surface: c.hint,
      onSurface: c.ink,
      outline: c.border,
      secondaryContainer: c.surface,
      onSecondaryContainer: c.inkMuted,
      tertiary: FwzColors.pink,
      surfaceContainer: c.surfaceRaised,
      inverseSurface: isDark ? const Color(0xFF140D24) : c.background,
    );
  }
}

/// Type styles of the v2 design: Chakra Petch for display and body (English),
/// Cairo for Arabic glyphs.
abstract final class FwzText {
  static const display = 'ChakraPetch';
  static const body = 'ChakraPetch';
  static const _fallback = ['Cairo'];

  static bool _rtl(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  /// Chakra Petch, italic bold by default. Arabic drops letter spacing.
  static TextStyle heading(
    BuildContext context, {
    required double size,
    Color? color,
    bool italic = true,
    FontWeight weight = FontWeight.w700,
    double? height,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: display,
      fontFamilyFallback: _fallback,
      fontSize: size.sp,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      fontWeight: weight,
      height: height,
      color: color,
      letterSpacing: _rtl(context) ? 0 : letterSpacing,
    );
  }

  /// Chakra Petch body text.
  static TextStyle text(
    BuildContext context, {
    required double size,
    Color? color,
    FontWeight weight = FontWeight.w400,
    double? height,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: body,
      fontFamilyFallback: _fallback,
      fontSize: size.sp,
      fontWeight: weight,
      height: height,
      color: color,
      letterSpacing: _rtl(context) ? 0 : letterSpacing,
    );
  }

  /// Uppercases Latin text; Arabic has no case so it is unchanged.
  static String upper(String value) => value.toUpperCase();
}

/// Corner radii of the v2 design (rounded, not chamfered).
abstract final class FwzRadius {
  /// Hero, live card, brand panels, message cards.
  static const double card = 20;

  /// Upcoming rows.
  static const double tile = 16;

  /// Buttons, social tiles, menu options.
  static const double button = 12;

  /// Tags and kicker chips.
  static const double chip = 6;

  /// Top of bottom sheets.
  static const double sheet = 24;
}

/// Motion values of the v2 design.
abstract final class FwzMotion {
  /// cubic-bezier(0.4, 0, 0.2, 1)
  static const standard = Cubic(0.4, 0, 0.2, 1);

  /// cubic-bezier(0.6, 0, 0.2, 1)
  static const sheen = Cubic(0.6, 0, 0.2, 1);

  static const heroFade = Duration(milliseconds: 600);
  static const heroSheen = Duration(milliseconds: 1100);
  static const heroAutoAdvance = Duration(seconds: 6);
  static const dots = Duration(milliseconds: 300);
  static const pulse = Duration(milliseconds: 2400);
  static const blink = Duration(milliseconds: 1200);
  static const accordion = Duration(milliseconds: 500);
  static const accordionBody = Duration(milliseconds: 400);
  static const accordionBodyDelay = Duration(milliseconds: 120);
  static const accordionZoom = Duration(seconds: 6);

  /// cubic-bezier(0.2, 0.8, 0.2, 1): entry gate title and sheets.
  static const gate = Cubic(0.2, 0.8, 0.2, 1);

  /// Entry gate timeline, from the tap.
  static const gateFade = Duration(milliseconds: 350);
  static const gateTitleDelay = Duration(milliseconds: 40);
  static const gateTitle = Duration(milliseconds: 600);
  static const gateBar = Duration(milliseconds: 800);

  /// The event page is pushed here, under the opaque gate.
  static const gateCovered = Duration(milliseconds: 300);

  /// The gate starts fading out here.
  static const gateReveal = Duration(milliseconds: 1050);
}
