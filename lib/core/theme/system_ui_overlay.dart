import 'package:flutter/services.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Status and navigation bar styling per brightness. The only place that
/// sets the system UI overlay style (used by main.dart and app.dart).
class AppSystemUiOverlay {
  const AppSystemUiOverlay._();

  /// [navBarColor] is the active theme's bottom bar colour (see
  /// `AppThemeColors.navBar`); without it the legacy bar colour is used.
  static SystemUiOverlayStyle forBrightness(
    Brightness brightness, {
    Color? navBarColor,
  }) {
    final isDark = brightness == Brightness.dark;
    final barColor =
        navBarColor ??
        (isDark ? AppColors.darkFooterBg : AppColors.navBarBgLight);
    final iconBrightness = isDark ? Brightness.light : Brightness.dark;

    return SystemUiOverlayStyle(
      // Transparent status bar; only the icon brightness flips.
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: iconBrightness,
      statusBarBrightness: isDark
          ? Brightness.dark
          : Brightness.light, // iOS status bar text color
      // One API covers both the 3-button bar and the gesture pill.
      systemNavigationBarColor: barColor,
      systemNavigationBarIconBrightness: iconBrightness,
      systemNavigationBarDividerColor: Colors.transparent,
      // Disables the Android 10+ contrast scrim over the nav bar color.
      systemNavigationBarContrastEnforced: false,
    );
  }
}
