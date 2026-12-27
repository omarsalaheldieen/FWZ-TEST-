import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/app_theme_controller.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/theme/event_theme_model.dart';
import 'package:material_ui/material_ui.dart';

/// Which theme face and weight a text kind takes.
enum EventTextRole { displayHeavy, displayBold, bodyRegular, bodyMedium, bodyBold }

/// The event type scale, one entry per text treatment in the Figma ESS
/// frames. Face and weight come from the theme ([role]); size, line height,
/// and letter spacing are fixed here. Casing is the caller's: the scale
/// never changes the text.
enum EventTextKind {
  displayXl(EventTextRole.displayBold, 42, 1, -0.5),
  displayLg(EventTextRole.displayBold, 32, 1, -0.4),
  displayMd(EventTextRole.displayBold, 28, 1, -0.4),
  displaySm(EventTextRole.displayBold, 26, 0.92, -0.4),
  titleLg(EventTextRole.displayBold, 22, 1.05, -0.3),
  titleMd(EventTextRole.displayBold, 18, 1.06, -0.2),
  heroHeavy(EventTextRole.displayHeavy, 24, 0.83, 0),
  heroHeavySm(EventTextRole.displayHeavy, 12, null, 0.3),
  bodyLg(EventTextRole.bodyRegular, 16, 1.5, 0),
  bodyMd(EventTextRole.bodyRegular, 14, 1.45, 0),
  bodySmLoose(EventTextRole.bodyRegular, 13, 1.5, 0),
  bodySm(EventTextRole.bodyRegular, 12, 1.4, 0),
  bodyLgMedium(EventTextRole.bodyMedium, 16, 1.25, 0),
  metaMedium(EventTextRole.bodyMedium, 11, 1.4, 0),
  labelLg(EventTextRole.bodyBold, 14, 1.3, 0),
  labelMd(EventTextRole.bodyBold, 13, 1.3, 0),
  buttonLg(EventTextRole.bodyMedium, 16, 1, 1.4),
  buttonMd(EventTextRole.bodyMedium, 14, 1, 1.4),
  buttonSm(EventTextRole.bodyMedium, 12, 1, 1.4),
  eyebrow(EventTextRole.bodyBold, 12, null, 2.5),
  badge(EventTextRole.bodyBold, 10, 1.2, 1),
  badgeWide(EventTextRole.bodyBold, 10, 1.2, 2);

  const EventTextKind(
    this.role,
    this.size,
    this.height,
    this.letterSpacing,
  );

  final EventTextRole role;

  /// Logical size before ScreenUtil scaling.
  final double size;

  /// Line height as a multiple of [size]; null = the font's own.
  final double? height;

  /// Latin letter spacing in logical pixels.
  final double letterSpacing;

  bool get isDisplay =>
      role == EventTextRole.displayBold || role == EventTextRole.displayHeavy;

  /// The display kind nearest a heading size (for size-driven helpers).
  static EventTextKind displayFor(double size) {
    if (size >= 37) return displayXl;
    if (size >= 30) return displayLg;
    if (size >= 27) return displayMd;
    if (size >= 24) return displaySm;
    if (size >= 20) return titleLg;
    return titleMd;
  }
}

/// Styles of the event type scale for one theme, mode and language.
class EventTextStyles {
  const EventTextStyles(
    this.theme,
    this.brightness,
    this.languageCode, {
    this.onFwz = false,
  });

  final EventThemeModel theme;
  final Brightness brightness;
  final String languageCode;

  /// True on an FWZ screen (no event theme around).
  final bool onFwz;

  /// Arabic text: no letter spacing, line height at least this.
  static const double arabicMinHeight = 1.25;

  bool get isArabic => languageCode == 'ar';

  /// The style of [kind]: theme face and weight, scale size, line height and
  /// spacing, `textPrimary` colour.
  TextStyle style(EventTextKind kind) {
    final type = theme.typographyFor(languageCode);
    final other = isArabic ? theme.en : theme.ar;
    final family = kind.isDisplay ? type.displayFont : type.bodyFont;
    final fallback = kind.isDisplay ? other.displayFont : other.bodyFont;
    final height = kind.height;
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: [fallback, if (fallback != 'Cairo') 'Cairo'],
      fontWeight: _weight(kind.role, type),
      fontStyle: FontStyle.normal,
      fontSize: kind.size.sp,
      height: isArabic
          ? math.max(height ?? arabicMinHeight, arabicMinHeight)
          : height,
      letterSpacing: isArabic ? 0 : kind.letterSpacing,
      color: theme.paletteFor(brightness).textPrimary,
    );
  }

  /// For widgets shown on FWZ and event screens: [fwz] on an FWZ screen,
  /// else the style of [kind].
  T or<T extends TextStyle?>(EventTextKind kind, {required T fwz}) =>
      onFwz ? fwz : style(kind) as T;

  static FontWeight _weight(EventTextRole role, EventTypography t) =>
      switch (role) {
        EventTextRole.displayHeavy => t.displayHeavy,
        EventTextRole.displayBold => t.displayBold,
        EventTextRole.bodyRegular => t.bodyRegular,
        EventTextRole.bodyMedium => t.bodyMedium,
        EventTextRole.bodyBold => t.bodyBold,
      };
}

extension EventTextContext on BuildContext {
  /// The event type scale for the theme around this context (the fallback
  /// theme outside an event).
  EventTextStyles get eventText {
    final theme =
        Theme.of(this).extension<EventThemeExtension>()?.theme ??
        AppThemeController.instance.value.eventTheme ??
        EventThemeModel.fallback;
    final data = Theme.of(this);
    final onFwz =
        data.extension<AppThemeColors>()?.isFwz ??
        AppThemeController.instance.value.isFwz;
    return EventTextStyles(
      theme,
      data.brightness,
      Localizations.localeOf(this).languageCode,
      onFwz: onFwz,
    );
  }
}

/// A text on the event type scale: [kind] sets face, weight, size, line
/// height and spacing; [color] and [style] go on top. [data] is shown as
/// given.
class EventText extends StatelessWidget {
  const EventText(
    this.data, {
    super.key,
    required this.kind,
    this.color,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.textDirection,
    this.softWrap,
  });

  final String data;
  final EventTextKind kind;
  final Color? color;

  /// Extra style (decoration, shadows, features) merged over the kind.
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final bool? softWrap;

  @override
  Widget build(BuildContext context) {
    final styles = context.eventText;
    var textStyle = styles.style(kind);
    if (style != null) textStyle = textStyle.merge(style);
    if (color != null) textStyle = textStyle.copyWith(color: color);
    return Text(
      data,
      style: textStyle,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      textDirection: textDirection,
      softWrap: softWrap,
    );
  }
}
