import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/app_theme_type.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Text that picks the font per script run (Arabic → Cairo), for API
/// text that may be Arabic whatever the UI locale.
class MixedScriptText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow overflow;
  final TextDirection? textDirection;

  const MixedScriptText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.textDirection,
  });

  static const String _arabicFont = 'Cairo';
  static const String _latinFont = 'ChakraPetch';

  /// Latin and Arabic faces for the runs. FWZ: the style's own Latin
  /// family (else ChakraPetch) and Cairo. Event theme: the theme's display
  /// pair when the style is on a display face, else its body pair.
  static ({String latin, String arabic}) _facesFor(
    BuildContext context,
    TextStyle style,
  ) {
    final family = style.fontFamily;
    if (context.appColors.themeType == AppThemeType.fwz) {
      final latin = family != null && family != _arabicFont
          ? family
          : _latinFont;
      return (latin: latin, arabic: _arabicFont);
    }
    final theme = context.eventTheme;
    final display =
        family == theme.en.displayFont || family == theme.ar.displayFont;
    return display
        ? (latin: theme.en.displayFont, arabic: theme.ar.displayFont)
        : (latin: theme.en.bodyFont, arabic: theme.ar.bodyFont);
  }

  static bool _isArabicRune(int rune) {
    return (rune >= 0x0600 && rune <= 0x06FF) || // Arabic
        (rune >= 0x0750 && rune <= 0x077F) || // Arabic Supplement
        (rune >= 0x08A0 && rune <= 0x08FF) || // Arabic Extended-A
        (rune >= 0xFB50 && rune <= 0xFDFF) || // Arabic Presentation Forms-A
        (rune >= 0xFE70 && rune <= 0xFEFF); // Arabic Presentation Forms-B
  }

  static final RegExp _neutralPattern = RegExp(
    r'[0-9\p{P}\p{S}]',
    unicode: true,
  );

  /// true = Arabic run, false = Latin/other run, null = neutral
  /// (doesn't force a script switch — attaches to the current run).
  static bool? _classifyRune(int rune) {
    if (_isArabicRune(rune)) return true;
    final char = String.fromCharCode(rune);
    if (char.trim().isEmpty) return null;
    if (_neutralPattern.hasMatch(char)) return null;
    return false;
  }

  List<InlineSpan> _buildSpans(
    TextStyle baseStyle,
    ({String latin, String arabic}) faces,
  ) {
    final runes = text.runes.toList();
    if (runes.isEmpty) return [TextSpan(text: text, style: baseStyle)];

    // Seed with the first strong (non-neutral) character's script. If the
    // whole string is neutral, default to Latin/Roboto.
    bool current = false;
    for (final rune in runes) {
      final classified = _classifyRune(rune);
      if (classified != null) {
        current = classified;
        break;
      }
    }

    final spans = <InlineSpan>[];
    final buffer = StringBuffer();

    void flush(bool isArabic) {
      if (buffer.isEmpty) return;
      spans.add(
        TextSpan(
          text: buffer.toString(),
          style: baseStyle.copyWith(
            fontFamily: isArabic ? faces.arabic : faces.latin,
          ),
        ),
      );
      buffer.clear();
    }

    for (final rune in runes) {
      final classified = _classifyRune(rune);
      final belongsToCurrentRun = classified == null || classified == current;
      if (!belongsToCurrentRun) {
        flush(current);
        current = classified!;
      }
      buffer.writeCharCode(rune);
    }
    flush(current);

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? DefaultTextStyle.of(context).style;
    return RichText(
      text: TextSpan(
        children: _buildSpans(baseStyle, _facesFor(context, baseStyle)),
      ),
      textAlign: textAlign ?? TextAlign.start,
      textDirection: textDirection ?? Directionality.of(context),
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
