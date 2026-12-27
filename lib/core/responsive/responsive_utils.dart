import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

enum DeviceType { mobile, tablet, desktop }

class ResponsiveUtils {
  // Breakpoints (based on shortestSide)
  static const double mobileMaxWidth = 600;
  static const double tabletMaxWidth = 900;

  /// Default content max widths (tablet/desktop).
  static const double tabletContentMaxWidth = 600;
  static const double desktopContentMaxWidth = 700;

  // Design sizes per device
  static const Size mobileDesignSize = Size(390, 844);
  static const Size tabletDesignSize = Size(768, 1024);
  static const Size desktopDesignSize = Size(1440, 900);

  static DeviceType getDeviceType(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    if (shortestSide < mobileMaxWidth) return DeviceType.mobile;
    if (shortestSide < tabletMaxWidth) return DeviceType.tablet;
    return DeviceType.desktop;
  }

  /// Device type from raw physical screen (no BuildContext needed).
  /// Used in ScreenUtilInit BEFORE the widget tree has a MediaQuery.
  static DeviceType getDeviceTypeFromWindow() {
    final view = ui.PlatformDispatcher.instance.implicitView;
    if (view == null) return DeviceType.mobile;
    final size = view.physicalSize / view.devicePixelRatio;
    final shortestSide = size.shortestSide;
    if (shortestSide < mobileMaxWidth) return DeviceType.mobile;
    if (shortestSide < tabletMaxWidth) return DeviceType.tablet;
    return DeviceType.desktop;
  }

  /// Design size for the current device (ScreenUtilInit.designSize).
  static Size designSizeForDevice() {
    switch (getDeviceTypeFromWindow()) {
      case DeviceType.mobile:
        return mobileDesignSize;
      case DeviceType.tablet:
        return tabletDesignSize;
      case DeviceType.desktop:
        return desktopDesignSize;
    }
  }

  static bool isMobile(BuildContext context) =>
      getDeviceType(context) == DeviceType.mobile;

  static bool isTablet(BuildContext context) =>
      getDeviceType(context) == DeviceType.tablet;

  static bool isDesktop(BuildContext context) =>
      getDeviceType(context) == DeviceType.desktop;

  /// Returns true for tablet OR desktop (useful for "not mobile" checks)
  static bool isLargeScreen(BuildContext context) => !isMobile(context);

  /// Content max-width per device (for centering content)
  static double contentMaxWidth(BuildContext context) {
    switch (getDeviceType(context)) {
      case DeviceType.mobile:
        return double.infinity;
      case DeviceType.tablet:
        return tabletContentMaxWidth;
      case DeviceType.desktop:
        return desktopContentMaxWidth;
    }
  }

  /// Grid cross-axis count per device
  static int gridColumns(BuildContext context) {
    switch (getDeviceType(context)) {
      case DeviceType.mobile:
        return 1;
      case DeviceType.tablet:
        return 2;
      case DeviceType.desktop:
        return 3;
    }
  }
}
