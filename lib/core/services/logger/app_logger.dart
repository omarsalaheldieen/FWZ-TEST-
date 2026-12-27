import 'package:fwz/core/config/app_config.dart';
import 'package:logger/logger.dart';

class AppLogger {
  AppLogger._internal();

  static final AppLogger _instance = AppLogger._internal();

  factory AppLogger() => _instance;

  late final Logger _logger = Logger(
    level: AppConfig.isDev ? Level.debug : Level.warning,
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 8,
      lineLength: 100,
      colors: AppConfig.isDev,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
    output: ConsoleOutput(),
  );

  /// Debug logs (DEV only)
  void debug(String message) {
    if (AppConfig.isDev) {
      _logger.d(message);
    }
  }

  /// Info logs (DEV only)
  void info(String message) {
    if (AppConfig.isDev) {
      _logger.i(message);
    }
  }

  /// Warnings — always emitted (even in production)
  void warning(String message) {
    _logger.w(message);
  }

  /// Errors — always emitted (even in production)
  void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }
}
