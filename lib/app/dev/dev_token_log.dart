import 'package:logger/logger.dart';

/// The unredacted log lines of the dev-only "Firebase sign-in token" action
/// (spec 009 T010, research R20; CLAUDE.md §5).
///
/// `AppLogger` runs every message through the Redactor, which masks anything
/// JWT-shaped, and a Firebase ID token is a JWT. This writer skips the
/// Redactor on purpose, for the token only. It is safe because:
///
/// - it lives under `lib/app/dev/`, which only `main_dev.dart` imports, so
///   prod never compiles it (`test/app/dev/dev_import_graph_test.dart`);
/// - its [DevelopmentFilter] drops everything outside debug builds, so even a
///   dev release build writes nothing;
/// - it writes at debug level, as §5 allows, and nothing else uses it.
///
/// The token goes out in numbered pieces, not one line, because Android's
/// logcat cuts a line at about 1 KB. Found on 2026-12-09: every token read
/// back from `adb logcat` was 996 characters with its signature cut off, and
/// the backend reported an invalid signature. Each piece carries the full
/// token length (`len=`), so a reader can tell a complete capture from a cut.
///
/// Maro chose this path on 2026-12-09 ("Dev-only raw line").
class DevTokenLog {
  /// Creates the writer. [output] lets a test capture the lines.
  DevTokenLog({LogOutput? output})
    : _logger = Logger(
        filter: DevelopmentFilter(),
        level: Level.debug,
        printer: SimplePrinter(colors: false),
        output: output,
      );

  // Android's logcat cuts a line at about 1 KB, and the level tag and the
  // header take some of it, so each piece stays well under that.
  static const int _maxPieceLength = 400;

  final Logger _logger;

  /// Writes [token] at debug level as numbered pieces of at most 400
  /// characters, one log line each, as `<prefix> <i>/<n> len=<length> <piece>`
  /// (`i` from 1). Joining the pieces in order rebuilds the token. An empty
  /// [token] writes nothing.
  void writeToken(String prefix, String token) {
    if (token.isEmpty) return;
    final count = (token.length / _maxPieceLength).ceil();
    for (var i = 0; i < count; i++) {
      final start = i * _maxPieceLength;
      final end = start + _maxPieceLength < token.length
          ? start + _maxPieceLength
          : token.length;
      _logger.d(
        '$prefix ${i + 1}/$count len=${token.length} '
        '${token.substring(start, end)}',
      );
    }
  }
}
