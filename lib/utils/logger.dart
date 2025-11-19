import 'dart:io';

class Logger {
  static void info(String message) {
    final timestamp = DateTime.now().toIso8601String();
    print('[$timestamp] [INFO] $message');
  }

  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    final timestamp = DateTime.now().toIso8601String();
    stderr.writeln('[$timestamp] [ERROR] $message');
    if (error != null) {
      stderr.writeln('Error: $error');
    }
    if (stackTrace != null) {
      stderr.writeln('Stack trace: $stackTrace');
    }
  }

  static void warning(String message) {
    final timestamp = DateTime.now().toIso8601String();
    print('[$timestamp] [WARNING] $message');
  }

  static void debug(String message) {
    final timestamp = DateTime.now().toIso8601String();
    print('[$timestamp] [DEBUG] $message');
  }
}
