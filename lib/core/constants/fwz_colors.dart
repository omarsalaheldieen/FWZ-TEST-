import 'package:material_ui/material_ui.dart';

/// FWZ brand colors (FWZ v2 design); `FwzTheme` is built from these and
/// [FwzPalette].
abstract final class FwzColors {
  static const green = Color(0xFF0AE065);
  static const greenDeep = Color(0xFF07A34A);
  static const pink = Color(0xFFFF0074);
  static const blue = Color(0xFF33B5E5);

  /// Info cards (border, icon) and their 25% fill base.
  static const info = Color(0xFF2E6BFF);
  static const infoFill = Color(0xFF1A46C7);

  /// Dark background, also the ink on green.
  static const deep = Color(0xFF201535);

  /// Media card background in both themes.
  static const plum = Color(0xFF2F1F4D);

  /// Modal barrier, rgba(16,10,28,0.6).
  static const scrim = Color(0x99100A1C);
}

/// FWZ surface and ink colors per brightness.
@immutable
class FwzPalette {
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color ink;

  /// Green that stays legible on [bg] (deeper in light mode).
  final Color accentInk;

  /// Text on an info card.
  final Color infoInk;
  final bool isDark;

  const FwzPalette._({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.ink,
    required this.accentInk,
    required this.infoInk,
    required this.isDark,
  });

  static const dark = FwzPalette._(
    bg: FwzColors.deep,
    surface: FwzColors.plum,
    surface2: Color(0xFF3D2A63),
    ink: Colors.white,
    accentInk: FwzColors.green,
    infoInk: Color(0xFFBED1FF),
    isDark: true,
  );

  static const light = FwzPalette._(
    bg: Color(0xFFF5F3F9),
    surface: Colors.white,
    surface2: Color(0xFFE8E3F1),
    ink: FwzColors.deep,
    accentInk: FwzColors.greenDeep,
    infoInk: Color(0xFF1A3FA8),
    isDark: false,
  );

  static FwzPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  Color inkAlpha(double alpha) => ink.withValues(alpha: alpha);
}

extension FwzPaletteContext on BuildContext {
  /// Shorthand for [FwzPalette.of].
  FwzPalette get fwz => FwzPalette.of(this);
}
