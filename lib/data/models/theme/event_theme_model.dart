import 'package:fwz/core/constants/event_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Which modes an event theme supports (`mode` in the theme response).
enum EventThemeMode {
  /// Always light, whatever the user's setting.
  light,

  /// Always dark, whatever the user's setting.
  dark,

  /// Follows the user's light / dark setting.
  both;

  /// `DARK` / `LIGHT` (any case); anything else, or none, is [both].
  static EventThemeMode parse(Object? value) =>
      switch (value is String ? value.trim().toUpperCase() : null) {
        'DARK' => dark,
        'LIGHT' => light,
        _ => both,
      };
}

/// An event's theme from GET /themes/:id: supported modes, colours per mode,
/// fonts per language, corner radii and the uppercase flag. Anything missing
/// or unknown keeps the [fallback] value.
@immutable
class EventThemeModel {
  const EventThemeModel({
    required this.id,
    required this.version,
    required this.updatedAt,
    required this.mode,
    required this.light,
    required this.dark,
    required this.en,
    required this.ar,
    required this.uppercase,
    required this.radius,
  });

  /// Empty for [fallback].
  final String id;
  final int version;
  final String updatedAt;
  final EventThemeMode mode;
  final EventPalette light;
  final EventPalette dark;
  final EventTypography en;
  final EventTypography ar;

  /// Sent by the backend; not applied. Casing comes from the code (text
  /// written with `.toUpperCase()` stays in capitals).
  final bool uppercase;
  final EventRadius radius;

  /// The ESS design: events with no `themeId` yet, and the defaults for any
  /// value a theme leaves out.
  static const fallback = EventThemeModel(
    id: '',
    version: 0,
    updatedAt: '',
    mode: EventThemeMode.both,
    light: EventPalette.fallbackLight,
    dark: EventPalette.fallbackDark,
    en: EventTypography.fallbackEn,
    ar: EventTypography.fallbackAr,
    uppercase: true,
    radius: EventRadius.fallback,
  );

  /// Identity for theme caches: a new version or edit builds a new theme.
  String get key => '$id/$version/$updatedAt/${mode.name}';

  /// The brightness this theme forces, or null when it follows the user's
  /// setting ([EventThemeMode.both]).
  Brightness? get fixedBrightness => switch (mode) {
    EventThemeMode.light => Brightness.light,
    EventThemeMode.dark => Brightness.dark,
    EventThemeMode.both => null,
  };

  /// The palette for [brightness] (the screen's mode, see [fixedBrightness]).
  EventPalette paletteFor(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// Fonts for a UI language.
  EventTypography typographyFor(String languageCode) =>
      languageCode == 'ar' ? ar : en;

  /// From the response's `data` object.
  factory EventThemeModel.fromJson(Map<String, dynamic> json) {
    const f = fallback;
    final colors = json['colors'] as Map<String, dynamic>?;
    final typography = json['typography'] as Map<String, dynamic>?;
    return EventThemeModel(
      id: json['id'] as String? ?? '',
      version: (json['version'] as num?)?.toInt() ?? 0,
      updatedAt: json['updatedAt'] as String? ?? '',
      mode: EventThemeMode.parse(json['mode']),
      light: EventPalette.fromJson(
        colors?['light'] as Map<String, dynamic>?,
        fallback: f.light,
      ),
      dark: EventPalette.fromJson(
        colors?['dark'] as Map<String, dynamic>?,
        fallback: f.dark,
      ),
      en: EventTypography.fromJson(
        typography?['en'] as Map<String, dynamic>?,
        fallback: f.en,
        fonts: EventTypography.englishFonts,
      ),
      ar: EventTypography.fromJson(
        typography?['ar'] as Map<String, dynamic>?,
        fallback: f.ar,
        fonts: EventTypography.arabicFonts,
      ),
      uppercase: typography?['uppercase'] as bool? ?? f.uppercase,
      radius: EventRadius.fromJson(
        json['radius'] as Map<String, dynamic>?,
        fallback: f.radius,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EventThemeModel && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// Fonts and weights of one language. Family names are pubspec families.
@immutable
class EventTypography {
  const EventTypography({
    required this.displayFont,
    required this.bodyFont,
    required this.displayHeavy,
    required this.displayBold,
    required this.bodyRegular,
    required this.bodyMedium,
    required this.bodyBold,
  });

  /// Headlines, titles, prices.
  final String displayFont;

  /// Everything else.
  final String bodyFont;
  final FontWeight displayHeavy;
  final FontWeight displayBold;
  final FontWeight bodyRegular;
  final FontWeight bodyMedium;
  final FontWeight bodyBold;

  /// Bundled Latin families a theme can name.
  static const englishFonts = {
    'Chakra Petch',
    'Rajdhani',
    'Barlow Condensed',
    'Saira Condensed',
    'Sora',
    'Poppins',
    'Rubik',
    'Roboto',
    'IBM Plex Sans',
    'Inter',
    'Manrope',
    'Nunito Sans',
    'DM Sans',
  };

  /// Bundled Arabic families a theme can name.
  static const arabicFonts = {
    'Changa',
    'Noto Kufi Arabic',
    'Alexandria',
    'IBM Plex Sans Arabic',
    'Readex Pro',
    'Noto Sans Arabic',
    'Cairo',
    'Tajawal',
    'Almarai',
  };

  static const fallbackEn = EventTypography(
    displayFont: 'Roboto',
    bodyFont: 'Roboto',
    displayHeavy: FontWeight.w800,
    displayBold: FontWeight.w700,
    bodyRegular: FontWeight.w400,
    bodyMedium: FontWeight.w500,
    bodyBold: FontWeight.w700,
  );

  static const fallbackAr = EventTypography(
    displayFont: 'Cairo',
    bodyFont: 'Cairo',
    displayHeavy: FontWeight.w800,
    displayBold: FontWeight.w700,
    bodyRegular: FontWeight.w400,
    bodyMedium: FontWeight.w500,
    bodyBold: FontWeight.w700,
  );

  /// A font not in [fonts] (not bundled) keeps the fallback font.
  factory EventTypography.fromJson(
    Map<String, dynamic>? json, {
    required EventTypography fallback,
    required Set<String> fonts,
  }) {
    final f = fallback;
    String font(String key, String orElse) {
      final value = (json?[key] as String?)?.trim();
      return value != null && fonts.contains(value) ? value : orElse;
    }

    FontWeight weight(String key, FontWeight orElse) {
      final value = (json?[key] as num?)?.round();
      if (value == null || value < 100 || value > 900) return orElse;
      return FontWeight.values[(value / 100).round() - 1];
    }

    return EventTypography(
      displayFont: font('displayFont', f.displayFont),
      bodyFont: font('bodyFont', f.bodyFont),
      displayHeavy: weight('displayHeavy', f.displayHeavy),
      displayBold: weight('displayBold', f.displayBold),
      bodyRegular: weight('bodyRegular', f.bodyRegular),
      bodyMedium: weight('bodyMedium', f.bodyMedium),
      bodyBold: weight('bodyBold', f.bodyBold),
    );
  }
}

/// Corner radius scale (logical pixels, before ScreenUtil scaling).
@immutable
class EventRadius {
  const EventRadius({
    required this.xxs,
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.xxxl,
    required this.full,
  });

  /// `2xs`.
  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;

  /// `2xl`.
  final double xxl;

  /// `3xl`.
  final double xxxl;

  /// Pills and round buttons. 999 (the fallback) is fully round: Flutter
  /// clamps it to half the shortest side.
  final double full;

  static const fallback = EventRadius(
    xxs: 2,
    xs: 4,
    sm: 8,
    md: 12,
    lg: 16,
    xl: 20,
    xxl: 24,
    xxxl: 32,
    full: 999,
  );

  factory EventRadius.fromJson(
    Map<String, dynamic>? json, {
    required EventRadius fallback,
  }) {
    double r(String key, double orElse) {
      final value = (json?[key] as num?)?.toDouble();
      return value != null && value >= 0 ? value : orElse;
    }

    final f = fallback;
    return EventRadius(
      xxs: r('2xs', f.xxs),
      xs: r('xs', f.xs),
      sm: r('sm', f.sm),
      md: r('md', f.md),
      lg: r('lg', f.lg),
      xl: r('xl', f.xl),
      xxl: r('2xl', f.xxl),
      xxxl: r('3xl', f.xxxl),
      full: r('full', f.full),
    );
  }

  @override
  String toString() =>
      'EventRadius(2xs $xxs, xs $xs, sm $sm, md $md, lg $lg, xl $xl, '
      '2xl $xxl, 3xl $xxxl, full $full)';
}
