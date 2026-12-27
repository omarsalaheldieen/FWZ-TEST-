import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:screen_brightness/screen_brightness.dart';

/// Raises this app's screen brightness while a scannable code is on screen.
/// App-scoped: the system setting is untouched and no permission is needed.
class ScreenBrightnessService {
  ScreenBrightnessService._();

  /// Full brightness until [restore]; a failure only leaves the screen as is.
  static Future<void> maximize() async {
    try {
      await ScreenBrightness.instance.setApplicationScreenBrightness(1.0);
    } catch (e, st) {
      AppLogger().error('[ScreenBrightnessService] maximize failed', e, st);
    }
  }

  /// Back to the brightness the device had before [maximize].
  static Future<void> restore() async {
    try {
      await ScreenBrightness.instance.resetApplicationScreenBrightness();
    } catch (e, st) {
      AppLogger().error('[ScreenBrightnessService] restore failed', e, st);
    }
  }
}
