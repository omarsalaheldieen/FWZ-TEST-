import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/app_theme_controller.dart';
import 'package:fwz/core/theme/app_theme_type.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:material_ui/material_ui.dart';

export 'package:fwz/core/theme/app_theme_type.dart';

/// Entry point for the app's themes: [AppThemeChoice] (FWZ or an event's
/// backend theme) × brightness × language. `AppThemeScope` and
/// `AppThemeController` pick one per screen.
abstract final class AppTheme {
  static final Map<String, ThemeData> _cache = {};

  /// Cached in release/profile; the screen scale is part of the key. A
  /// theme built at a non-positive scale (0×0 first frame) isn't cached.
  static ThemeData of(
    AppThemeChoice choice,
    Brightness brightness,
    String languageCode,
  ) {
    ThemeData create() => switch (choice.eventTheme) {
      null => FwzTheme.build(brightness, languageCode),
      final EventThemeModel event => EventTheme.build(
        event,
        brightness,
        languageCode,
      ),
    };
    // No cache in debug, so hot reload picks up colour changes.
    if (kDebugMode) return create();
    final scale = _textScale();
    if (scale == null) return create();
    final key =
        '${choice.key}/${brightness.name}/$languageCode/'
        '${scale.toStringAsFixed(4)}';
    return _cache[key] ??= create();
  }

  /// ScreenUtil's text scale, or null while it is unusable (not configured
  /// yet, or a zero-size window).
  static double? _textScale() {
    try {
      final scale = ScreenUtil().scaleText;
      return scale.isFinite && scale > 0 ? scale : null;
    } catch (_) {
      return null;
    }
  }

  static ThemeData light(AppThemeChoice choice, String languageCode) =>
      of(choice, Brightness.light, languageCode);

  static ThemeData dark(AppThemeChoice choice, String languageCode) =>
      of(choice, Brightness.dark, languageCode);

  /// Shared ThemeData assembly: every theme uses the same text scale and
  /// differs in colours, faces and weights. [weightOf] maps each slot's
  /// weight onto the theme's weights.
  static ThemeData build({
    required ColorScheme scheme,
    required AppThemeColors colors,
    required String languageCode,
    required String bodyFamily,
    required FontWeight titleLargeWeight,
    required Color navSelected,
    required Color navUnselected,
    Color? navBackground,
    Color? ink,
    Color? scaffoldBackground,
    String headlineFamily = 'ChakraPetch',
    String arabicBodyFamily = 'Cairo',
    String arabicHeadlineFamily = 'Cairo',
    bool? headlineItalic,
    FontWeight headlineWeight = FontWeight.w700,
    FontWeight Function(FontWeight slot)? weightOf,
    List<ThemeExtension<dynamic>> extensions = const [],
  }) {
    const arabic = 'Cairo';
    final isArabic = languageCode == 'ar';
    final body = isArabic ? arabicBodyFamily : bodyFamily;
    final headline = isArabic ? arabicHeadlineFamily : headlineFamily;
    // The other script's face, then Cairo for anything still missing.
    List<String> fallbackFor(String other) => [
      other,
      if (other != arabic) arabic,
    ];
    final bodyFallback = fallbackFor(isArabic ? bodyFamily : arabicBodyFamily);
    final headlineFallback = fallbackFor(
      isArabic ? headlineFamily : arabicHeadlineFamily,
    );
    final italicHeadline =
        !isArabic && (headlineItalic ?? colors.themeType == AppThemeType.fwz);
    final textInk = ink ?? scheme.onPrimary;

    TextStyle style(double size, FontWeight weight) {
      return TextStyle(
        fontFamily: body,
        fontFamilyFallback: bodyFallback,
        fontWeight: weightOf?.call(weight) ?? weight,
        fontStyle: FontStyle.normal,
        color: textInk,
        fontSize: size.sp,
      );
    }

    TextStyle headlineStyle(double size) {
      return TextStyle(
        fontFamily: headline,
        fontFamilyFallback: headlineFallback,
        fontWeight: headlineWeight,
        fontStyle: italicHeadline ? FontStyle.italic : FontStyle.normal,
        letterSpacing: 0,
        color: textInk,
        fontSize: size.sp,
      );
    }

    final base = ThemeData(
      brightness: scheme.brightness,
      primaryColor: scheme.primary,
      scaffoldBackgroundColor: scaffoldBackground ?? colors.background,
      colorScheme: scheme,
      fontFamily: body,
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: navBackground,
        selectedItemColor: navSelected,
        unselectedItemColor: navUnselected,
      ),
      textTheme: TextTheme(
        // Titles / headings
        titleLarge: style(30, titleLargeWeight),
        titleMedium: style(16, FontWeight.w600),
        titleSmall: style(14, FontWeight.w500),
        // Labels / buttons / small headers
        labelLarge: style(16, FontWeight.w500),
        labelMedium: style(14, FontWeight.w900),
        labelSmall: style(12, FontWeight.w400),
        // Body text / paragraphs
        bodyLarge: style(16, FontWeight.w400),
        bodyMedium: style(14, FontWeight.w400),
        bodySmall: style(12, FontWeight.w400),
      ),
      extensions: [colors, ...extensions],
    );

    // Added after construction: ThemeData applies `fontFamily` to every
    // slot, which would replace the headline face.
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: headlineStyle(44),
        displayMedium: headlineStyle(40),
        displaySmall: headlineStyle(36),
      ),
    );
  }
}

extension AppHeadingStyle on BuildContext {
  /// Style of the headings FWZ draws italic (home section titles, card
  /// titles): italic there, upright in event themes.
  FontStyle get headingFontStyle {
    final type =
        Theme.of(this).extension<AppThemeColors>()?.themeType ??
        AppThemeController.instance.value.type;
    return switch (type) {
      AppThemeType.fwz => FontStyle.italic,
      AppThemeType.event => FontStyle.normal,
    };
  }
}
