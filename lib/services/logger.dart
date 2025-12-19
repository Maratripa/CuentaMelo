import 'package:logger/logger.dart';

class Log {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    )
  );

  // Blue: info
  static void i(String message) {
    _logger.i(message);
  }

  // Green: Debug
  static void d(String message) {
    _logger.d(message);
  }

  // Yellow: Warning
  static void w(String message) {
    _logger.w(message);
  }

  // Red: Error
  static void e(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }
}