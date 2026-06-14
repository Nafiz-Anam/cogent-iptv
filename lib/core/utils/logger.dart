import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

class AppLogger {
  AppLogger._();

  static void debug(String message, [Object? data]) =>
      _log(LogLevel.debug, message, data);

  static void info(String message, [Object? data]) =>
      _log(LogLevel.info, message, data);

  static void warning(String message, [Object? data]) =>
      _log(LogLevel.warning, message, data);

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.error, message, error);
    if (stackTrace != null && kDebugMode) {
      debugPrint(stackTrace.toString());
    }
  }

  static void _log(LogLevel level, String message, [Object? data]) {
    if (!kDebugMode) return;
    final prefix = switch (level) {
      LogLevel.debug => '🔍 DEBUG',
      LogLevel.info => '✅ INFO',
      LogLevel.warning => '⚠️ WARN',
      LogLevel.error => '❌ ERROR',
    };
    final dataStr = data != null ? '\n  → $data' : '';
    debugPrint('[$prefix] $message$dataStr');
  }
}
