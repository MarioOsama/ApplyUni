import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// The app's only logger. `print` and `debugPrint` are banned.
///
/// Debug builds log every level; release builds log `warning` and above.
/// Every message and error string goes through [Redactor.redactText] first,
/// so personal data never reaches the console.
class AppLogger {
  /// Creates an [AppLogger].
  ///
  /// [output] replaces the console output, which lets tests capture lines.
  AppLogger({
    required Redactor redactor,
    bool isRelease = kReleaseMode,
    LogOutput? output,
  }) : _redactor = redactor,
       _logger = Logger(
         // The default DevelopmentFilter drops everything in release builds,
         // which would silence warnings and errors there. ProductionFilter
         // lets the level alone decide.
         filter: ProductionFilter(),
         level: isRelease ? Level.warning : Level.trace,
         printer: PrettyPrinter(
           methodCount: 0,
           // ANSI colours and emojis render as noise in logcat and Xcode.
           colors: false,
           printEmojis: false,
         ),
         output: output,
       );

  final Redactor _redactor;
  final Logger _logger;

  /// Logs diagnostic detail that is only useful while developing.
  void debug(String message) => _logger.d(_redactor.redactText(message));

  /// Logs a notable but expected event.
  void info(String message) => _logger.i(_redactor.redactText(message));

  /// Logs an unexpected but recoverable situation.
  void warning(String message) => _logger.w(_redactor.redactText(message));

  /// Logs a failure, with the [error] and [stackTrace] that caused it.
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.e(
      _redactor.redactText(message),
      // The printer calls toString() on the error, which can embed personal
      // data (for example a server message), so only redacted text is passed.
      error: error == null ? null : _redactor.redactText(error.toString()),
      stackTrace: stackTrace,
    );
  }
}
