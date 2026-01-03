import 'dart:developer' as developer;

class Logger {
  static const String _defaultTag = 'MentalHealthApp';
  
  static void info(String message, [String? tag]) {
    developer.log(message, name: tag ?? _defaultTag, level: 800);
  }
  
  static void error(String message, [String? tag, Object? error, StackTrace? stackTrace]) {
    developer.log(
      message,
      name: tag ?? _defaultTag,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
  
  static void debug(String message, [String? tag]) {
    developer.log(message, name: tag ?? _defaultTag, level: 500);
  }
  
  static void warning(String message, [String? tag]) {
    developer.log(message, name: tag ?? _defaultTag, level: 900);
  }
}