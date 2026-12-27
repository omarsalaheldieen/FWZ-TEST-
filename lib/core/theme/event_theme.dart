import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/app_theme_controller.dart';
import 'package:fwz/core/theme/app_theme_type.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/data/models/theme/event_theme_model.dart';
import 'package:material_ui/material_ui.dart';

/// An event's theme from the backend: colours from its palette, fonts and
/// weights from its typography (per language).
abstract final class EventTheme {
  static ThemeData build(
    EventThemeModel theme,
    Brightness brightness,
    String languageCode,
  ) {
    final p = theme.paletteFor(brightness);
    final en = theme.en;
    final ar = theme.ar;
    final type = theme.typographyFor(languageCode);

    FontWeight weightOf(FontWeight slot) {
      if (slot.value <= 400) return type.bodyRegular;
      if (slot.value < 700) return type.bodyMedium;
      return type.bodyBold;
    }

    return AppTheme.build(
      scheme: _scheme(p),
      colors: colors(brightness),
      ink: p.textPrimary,
      scaffoldBackground: p.bgCanvas,
      languageCode: languageCode,
      bodyFamily: en.bodyFont,
      headlineFamily: en.displayFont,
      arabicBodyFamily: ar.bodyFont,
      arabicHeadlineFamily: ar.displayFont,
      headlineItalic: false,
      headlineWeight: type.displayBold,
      weightOf: weightOf,
      titleLargeWeight: type.bodyBold,
      navSelected: p.textAccent,
      navUnselected: p.textTertiary,
      navBackground: p.bgSurface,
      extensions: [EventThemeExtension(theme)],
    ).copyWith(
      // The dim layer behind every bottom sheet
      bottomSheetTheme: BottomSheetThemeData(modalBarrierColor: p.bgOverlay),
    );
  }

  /// The role colours FWZ widgets read, kept as FWZ's own values: event
  /// widgets read [EventPalette] only, so these only mark the theme as an
  /// event theme for [AppThemeColors.isFwz].
  static AppThemeColors colors(Brightness brightness) =>
      FwzTheme.colors(brightness).copyWith(themeType: AppThemeType.event);

  /// Material's own colour roles, for built-in widget defaults only (ripple,
  /// selection, dialogs). Not read by app code: read [EventPalette].
  static ColorScheme _scheme(EventPalette p) {
    final base = p.isDark
        ? const ColorScheme.dark()
        : const ColorScheme.light();
    return base.copyWith(
      primary: p.actionPrimaryBg,
      onPrimary: p.textOnPrimary,
      secondary: p.actionSecondaryFg,
      onSecondary: p.textOnSecondary,
      error: p.statusDangerFg,
      onError: p.textOnStatus,
      surface: p.bgSurface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      surfaceContainerLowest: p.bgSurfaceSunken,
      surfaceContainerLow: p.bgSurface,
      surfaceContainer: p.bgSurfaceRaised,
      surfaceContainerHigh: p.bgSurfaceRaised,
      surfaceContainerHighest: p.bgSurfaceRaised,
      outline: p.borderDefault,
      outlineVariant: p.borderSubtle,
      inverseSurface: p.textPrimary,
      onInverseSurface: p.bgCanvas,
      scrim: p.bgOverlay,
    );
  }
}

/// Carries the event theme inside its ThemeData, so `context.eventColors`
/// and [EventThemeContext] read the theme of the nearest scope.
@immutable
class EventThemeExtension extends ThemeExtension<EventThemeExtension> {
  const EventThemeExtension(this.theme);

  final EventThemeModel theme;

  @override
  EventThemeExtension copyWith({EventThemeModel? theme}) =>
      EventThemeExtension(theme ?? this.theme);

  @override
  EventThemeExtension lerp(EventThemeExtension? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension EventThemeContext on BuildContext {
  /// The open event's theme (its `AppThemeScope`, or the route's theme).
  EventThemeModel get eventTheme =>
      Theme.of(this).extension<EventThemeExtension>()?.theme ??
      AppThemeController.instance.value.eventTheme ??
      EventThemeModel.fallback;

  /// The open event's corner radius scale.
  EventRadius get eventRadius => eventTheme.radius;

  /// The open event's fonts for the UI language.
  EventTypography get eventTypography =>
      eventTheme.typographyFor(Localizations.localeOf(this).languageCode);
}

/// A step on the event corner radius scale (`2xs` is [xxs], `2xl` [xxl],
/// `3xl` [xxxl]).
enum EventRadiusToken { xxs, xs, sm, md, lg, xl, xxl, xxxl, full }

/// The open event's corner radii, scaled for the screen.
class EventRadii {
  const EventRadii(this.scale, {required this.onFwz});

  final EventRadius scale;

  /// True on FWZ screens, where [or] keeps the widget's FWZ radius.
  final bool onFwz;

  double value(EventRadiusToken token) => switch (token) {
    EventRadiusToken.xxs => scale.xxs.r,
    EventRadiusToken.xs => scale.xs.r,
    EventRadiusToken.sm => scale.sm.r,
    EventRadiusToken.md => scale.md.r,
    EventRadiusToken.lg => scale.lg.r,
    EventRadiusToken.xl => scale.xl.r,
    EventRadiusToken.xxl => scale.xxl.r,
    EventRadiusToken.xxxl => scale.xxxl.r,
    EventRadiusToken.full => scale.full.r,
  };

  Radius radius(EventRadiusToken token) => Radius.circular(value(token));

  BorderRadius all(EventRadiusToken token) => BorderRadius.all(radius(token));

  BorderRadius top(EventRadiusToken token) =>
      BorderRadius.vertical(top: radius(token));

  BorderRadius bottom(EventRadiusToken token) =>
      BorderRadius.vertical(bottom: radius(token));

  BorderRadius get xxs => all(EventRadiusToken.xxs);
  BorderRadius get xs => all(EventRadiusToken.xs);
  BorderRadius get sm => all(EventRadiusToken.sm);
  BorderRadius get md => all(EventRadiusToken.md);
  BorderRadius get lg => all(EventRadiusToken.lg);
  BorderRadius get xl => all(EventRadiusToken.xl);
  BorderRadius get xxl => all(EventRadiusToken.xxl);
  BorderRadius get xxxl => all(EventRadiusToken.xxxl);
  BorderRadius get full => all(EventRadiusToken.full);

  /// Unscaled design px of [token] (for widgets that scale it themselves).
  double px(EventRadiusToken token) => switch (token) {
    EventRadiusToken.xxs => scale.xxs,
    EventRadiusToken.xs => scale.xs,
    EventRadiusToken.sm => scale.sm,
    EventRadiusToken.md => scale.md,
    EventRadiusToken.lg => scale.lg,
    EventRadiusToken.xl => scale.xl,
    EventRadiusToken.xxl => scale.xxl,
    EventRadiusToken.xxxl => scale.xxxl,
    EventRadiusToken.full => scale.full,
  };

  /// [px] on event screens, [fwz] on FWZ screens (both unscaled).
  double pxOr(EventRadiusToken token, {required double fwz}) =>
      onFwz ? fwz : px(token);

  /// [token] on event screens, [fwz] (design px) on FWZ screens.
  double valueOr(EventRadiusToken token, {required double fwz}) =>
      onFwz ? fwz.r : value(token);

  /// [token] on event screens, [fwz] (design px) on FWZ screens.
  BorderRadius or(EventRadiusToken token, {required double fwz}) =>
      BorderRadius.circular(valueOr(token, fwz: fwz));

  /// Top corners only: [token] on event screens, [fwz] on FWZ screens.
  BorderRadius topOr(EventRadiusToken token, {required double fwz}) =>
      BorderRadius.vertical(top: Radius.circular(valueOr(token, fwz: fwz)));
}

extension EventRadiiContext on BuildContext {
  /// The open event's corner radii; see [EventRadii.or] for shared widgets.
  EventRadii get eventRadii {
    final data = Theme.of(this);
    final onFwz =
        data.extension<AppThemeColors>()?.isFwz ??
        AppThemeController.instance.value.isFwz;
    return EventRadii(eventRadius, onFwz: onFwz);
  }
}
