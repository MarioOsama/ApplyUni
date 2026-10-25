// The design-token gate CI runs after Analyze (spec 002, research R12).
//
// It turns SC-002 ("a search finds no hardcoded colors or font sizes") and
// the dev-code boundary (R11) into a failing check instead of a manual one.
// Like tool/check_coverage.dart it needs nothing beyond the SDK, so CI can
// run it with no extra `pub get` and no package that could drift from the
// pin.
//
// Usage: dart run tool/check_design_tokens.dart [package-root]
//
// Exit codes:
//   0  no violations
//   1  at least one violation
//   2  `lib/` is missing or unreadable, or the arguments are wrong
import 'dart:io';

/// Exit code when no file breaks a rule.
const int exitPassed = 0;

/// Exit code when at least one violation is found.
const int exitViolations = 1;

// Kept apart from [exitViolations] so a broken pipeline (wrong working
// directory) is not mistaken for a real token violation.
/// Exit code when `lib/` cannot be read, or the arguments are wrong.
const int exitInputError = 2;

/// The package name, used to recognise `package:` imports of our own code.
const String packageName = 'apply_uni_app';

/// The rules the scan enforces, in the order of the T009 task text.
enum TokenRule {
  /// `Color(0x…)`, or `Colors.` other than `Colors.transparent`.
  literalColor(1, 'literal color; use an AppColors token'),

  /// `fontSize:` followed by a numeric literal.
  literalFontSize(2, 'literal font size; use an AppTypography style'),

  /// A non-zero numeric literal inside a padding, radius, `SizedBox`
  /// width/height or `BoxConstraints`.
  layoutLiteral(3, 'literal layout number; use an AppSpacing/AppRadii token'),

  /// A numeric literal followed by `.w`, `.h`, `.r` or `.sp`.
  screenUtilExtension(4, 'ScreenUtil scaling outside lib/core/theme/'),

  /// `flutter_screenutil` imported outside the theme and `app.dart`.
  screenUtilImport(5, 'flutter_screenutil imported outside lib/core/theme/'),

  /// `lib/app/dev/` imported from code that prod compiles.
  devImport(6, 'lib/app/dev/ imported outside lib/app/dev/ and main_dev'),

  /// A plumage token used outside the tracker and apricot components.
  plumage(7, 'plumage color outside the tracker components (FR-003)');

  const TokenRule(this.number, this.message);

  /// The rule's number in the T009 task text.
  final int number;

  /// A one-line explanation printed next to each violation.
  final String message;
}

/// One place where a file breaks a [TokenRule].
class Violation {
  /// Creates a violation of [rule] at [line] of [path].
  const Violation({
    required this.path,
    required this.line,
    required this.rule,
    required this.snippet,
  });

  /// The path relative to the package root, with forward slashes, for
  /// example `lib/core/widgets/app_scaffold.dart`.
  final String path;

  /// The 1-based line of the offending text.
  final int line;

  /// The rule that was broken.
  final TokenRule rule;

  /// The offending source line, trimmed.
  final String snippet;

  @override
  String toString() =>
      '$path:$line: rule ${rule.number}, ${rule.message}\n    $snippet';
}

/// Whether the file at [path] is in the scan's scope.
///
/// [path] is relative to the package root with forward slashes. The theme
/// is where literals and scaling are meant to live, and `lib/l10n/` and the
/// `*.g.dart` / `*.freezed.dart` files are generated.
bool isScanned(String path) =>
    path.startsWith('lib/') &&
    path.endsWith('.dart') &&
    !path.endsWith('.g.dart') &&
    !path.endsWith('.freezed.dart') &&
    !path.startsWith('lib/core/theme/') &&
    !path.startsWith('lib/l10n/');

/// Scans [sources], a map of package-relative path to file contents, and
/// returns every violation sorted by path, line and rule.
///
/// Paths outside [isScanned] are skipped, so callers may pass all of `lib/`.
List<Violation> scanSources(Map<String, String> sources) {
  final violations = <Violation>[];
  for (final MapEntry(key: rawPath, value: source) in sources.entries) {
    final path = rawPath.replaceAll(r'\', '/');
    if (!isScanned(path)) continue;
    violations.addAll(scanFile(path, source));
  }
  return violations..sort(_compareViolations);
}

int _compareViolations(Violation a, Violation b) {
  final byPath = a.path.compareTo(b.path);
  if (byPath != 0) return byPath;
  final byLine = a.line.compareTo(b.line);
  if (byLine != 0) return byLine;
  return a.rule.number.compareTo(b.rule.number);
}

/// Applies every rule to one file, whatever its path.
///
/// Use [scanSources] to also apply the scope filter.
List<Violation> scanFile(String path, String source) {
  final masked = MaskedSource.parse(source);
  final lines = _LineIndex(source);
  // Keyed by rule and offset: one literal inside both `BorderRadius.all(`
  // and `Radius.circular(` is reported once.
  final found = <String, Violation>{};

  void report(TokenRule rule, int offset) {
    found.putIfAbsent('${rule.name}@$offset', () {
      final line = lines.lineOf(offset);
      return Violation(
        path: path,
        line: line,
        rule: rule,
        snippet: lines.textOf(line).trim(),
      );
    });
  }

  final code = masked.code;
  for (final match in _literalColor.allMatches(code)) {
    report(TokenRule.literalColor, match.start);
  }
  for (final match in _literalFontSize.allMatches(code)) {
    report(TokenRule.literalFontSize, match.start + match[0]!.length - 1);
  }
  for (final offset in _layoutLiteralOffsets(code)) {
    report(TokenRule.layoutLiteral, offset);
  }
  for (final match in _screenUtilExtension.allMatches(code)) {
    report(TokenRule.screenUtilExtension, match.start);
  }
  if (!_plumageAllowed(path)) {
    for (final match in _plumage.allMatches(code)) {
      report(TokenRule.plumage, match.start);
    }
  }
  for (final directive in masked.directiveUris()) {
    final uri = directive.uri;
    if (uri.startsWith('package:flutter_screenutil/') &&
        !_screenUtilImportAllowed(path)) {
      report(TokenRule.screenUtilImport, directive.offset);
    }
    if (_targetsDevFolder(path, uri) && !_devImportAllowed(path)) {
      report(TokenRule.devImport, directive.offset);
    }
  }
  return found.values.toList();
}

// Rule 1. `\b` keeps `AppColors.navy` out, since `p` and `C` are both word
// characters. Whitespace after `Color(` is allowed so formatting can't hide a
// hex literal.
final RegExp _literalColor = RegExp(
  r'Color\(\s*0[xX]|\bColors\.(?!transparent\b)',
);

// Rule 2. The match ends on the literal's first character, so the reported
// line is the literal's line even when the formatter wraps after the colon.
final RegExp _literalFontSize = RegExp(r'\bfontSize\s*:\s*\.?\d');

// Rule 4, verbatim from the task. `Color.r` has no digits and `1.3` has no
// extension, so neither matches; `s16.w` has no word boundary before `16`.
final RegExp _screenUtilExtension = RegExp(r'\b\d+(\.\d+)?\.(w|h|r|sp)\b');

// Rule 7.
final RegExp _plumage = RegExp(r'\bplumage');

// A Dart numeric literal: decimal, double (with optional exponent) or hex.
// The lookbehind keeps digits inside identifiers (`plumage1`, `s16`) and
// record fields (`$1`) out. There is deliberately no lookahead on `.`, so
// `16` in `16.w` is still a literal.
final RegExp _numericLiteral = RegExp(
  r'(?<![\w$])(?:0[xX][0-9a-fA-F]+|\d+(?:\.\d+)?(?:[eE][+-]?\d+)?'
  r'|\.\d+(?:[eE][+-]?\d+)?)',
);

// Rule 3 calls whose whole argument list is checked. `EdgeInsets*` and
// `BorderRadius*` are wildcards in the task text, so any class with that
// prefix and any named constructor (`EdgeInsetsDirectional.only(`,
// `BorderRadius.circular(`) counts. `Radius.circular(` and `BoxConstraints(`
// are taken literally.
final RegExp _layoutCall = RegExp(
  r'\b(?:(?:EdgeInsets|BorderRadius)\w*(?:\.\w+)?|Radius\.circular'
  r'|BoxConstraints)\s*\(',
);

// Rule 3 for `SizedBox(`: only its `width:` and `height:` values are
// checked, so a child's `maxLines: 2` is not a layout number.
final RegExp _sizedBoxCall = RegExp(r'\bSizedBox\s*\(');
final RegExp _sizeArgument = RegExp(r'^\s*(?:width|height)\s*:');

Iterable<int> _layoutLiteralOffsets(String code) sync* {
  for (final call in _layoutCall.allMatches(code)) {
    final open = call.end - 1;
    final close = _matchingClose(code, open);
    yield* _nonZeroLiterals(code, open + 1, close);
  }
  for (final call in _sizedBoxCall.allMatches(code)) {
    final open = call.end - 1;
    for (final (start, end) in _topLevelArguments(code, open)) {
      final argument = code.substring(start, end);
      final label = _sizeArgument.firstMatch(argument);
      if (label == null) continue;
      yield* _nonZeroLiterals(code, start + label.end, end);
    }
  }
}

Iterable<int> _nonZeroLiterals(String code, int start, int end) sync* {
  for (final literal in _numericLiteral.allMatches(code, start)) {
    if (literal.start >= end) break;
    if (_numericValue(literal[0]!) == 0) continue;
    yield literal.start;
  }
}

num _numericValue(String literal) {
  if (literal.startsWith('0x') || literal.startsWith('0X')) {
    return int.parse(literal.substring(2), radix: 16);
  }
  return double.parse(literal);
}

const String _openers = '([{';
const String _closers = ')]}';

// Returns the index of the bracket that closes the one at [open], or the end
// of [code] when it is unbalanced (a file the analyzer would reject anyway).
// Strings and comments are already masked, so brackets inside them are gone.
int _matchingClose(String code, int open) {
  var depth = 0;
  for (var i = open; i < code.length; i++) {
    final char = code[i];
    if (_openers.contains(char)) {
      depth++;
    } else if (_closers.contains(char)) {
      depth--;
      if (depth == 0) return i;
    }
  }
  return code.length;
}

// Splits the argument list that opens at [open] on its top-level commas and
// returns each argument as a (start, end) range of [code].
List<(int, int)> _topLevelArguments(String code, int open) {
  final close = _matchingClose(code, open);
  final arguments = <(int, int)>[];
  var depth = 0;
  var start = open + 1;
  for (var i = open + 1; i < close; i++) {
    final char = code[i];
    if (_openers.contains(char)) {
      depth++;
    } else if (_closers.contains(char)) {
      depth--;
    } else if (char == ',' && depth == 0) {
      arguments.add((start, i));
      start = i + 1;
    }
  }
  arguments.add((start, close));
  return arguments;
}

// Rule 5. `lib/core/theme/` is out of scope anyway; it is listed so the
// rule reads like the task text if the scope ever changes.
bool _screenUtilImportAllowed(String path) =>
    path.startsWith('lib/core/theme/') || path == 'lib/app/app.dart';

// Rule 6.
bool _devImportAllowed(String path) =>
    path.startsWith('lib/app/dev/') || path == 'lib/main_dev.dart';

/// The folder whose code prod must never compile (research R11).
const String _devFolder = 'lib/app/dev/';

// very_good_analysis already enforces package imports in lib/, but a
// relative `../dev/x.dart` would still compile the dev code into prod, so
// relative URIs are resolved against the importing file as well.
bool _targetsDevFolder(String path, String uri) {
  if (uri.startsWith('package:$packageName/app/dev/')) return true;
  if (uri.contains(':')) return false;
  final resolved = Uri.parse('file:///$path').resolve(uri).path;
  return resolved.startsWith('/$_devFolder');
}

// Rule 7. The tracker components and the apricot tones are the only widgets
// FR-003 lets use plumage; the gallery shows the swatches.
const Set<String> _plumageFiles = {
  'lib/core/widgets/app_progress_segments.dart',
  'lib/core/widgets/app_tracker_timeline.dart',
  'lib/core/widgets/app_status_chip.dart',
  'lib/core/widgets/app_notification_row.dart',
};

bool _plumageAllowed(String path) =>
    path.startsWith('lib/core/theme/') ||
    path.startsWith('lib/app/dev/gallery/') ||
    _plumageFiles.contains(path);

/// One URI of an `import` or `export` directive.
class DirectiveUri {
  /// Creates the [uri] whose opening quote is at [offset].
  const DirectiveUri(this.uri, this.offset);

  /// The URI as written, without quotes.
  final String uri;

  /// The offset of the URI's opening quote in the source.
  final int offset;
}

/// A Dart source with comments and string contents replaced by spaces.
///
/// The rules work on [code] so that doc comments (which very_good_analysis
/// requires, and which mention things like `16.w` or `Colors.`) and
/// user-facing strings are never flagged. [code] has the same length as the
/// source, and line breaks are kept, so every offset and line number in it
/// matches the original file.
///
/// String quotes are kept, so brackets and directives stay recognisable.
/// Code inside `${…}` interpolation is kept and scanned, because it is real
/// code: `'${Colors.red}'` is still a literal color. A bare `$name`
/// interpolation is masked; an identifier can't hold a literal.
class MaskedSource {
  MaskedSource._(this.code, this._source, this._strings);

  /// Masks [source].
  factory MaskedSource.parse(String source) => _Masker(source).run();

  /// The masked source.
  final String code;

  final String _source;

  // (literal start, content start, content end) offsets of every string
  // literal with no interpolation, in source order.
  final List<(int, int, int)> _strings;

  static final RegExp _directive = RegExp(
    r'^[ \t]*(?:import|export)\b',
    multiLine: true,
  );

  /// The URIs of every `import` and `export` directive, including the
  /// alternatives of conditional imports.
  ///
  /// Directives are found in [code], so a commented-out import is ignored.
  List<DirectiveUri> directiveUris() {
    final uris = <DirectiveUri>[];
    for (final directive in _directive.allMatches(code)) {
      final semicolon = code.indexOf(';', directive.end);
      final end = semicolon == -1 ? code.length : semicolon;
      for (final (open, contentStart, contentEnd) in _strings) {
        if (open < directive.end) continue;
        if (open >= end) break;
        uris.add(
          DirectiveUri(_source.substring(contentStart, contentEnd), open),
        );
      }
    }
    return uris;
  }
}

// Lexer state for one open string literal.
class _StringFrame {
  _StringFrame({
    required this.start,
    required this.quote,
    required this.triple,
    required this.raw,
  });

  final int start;
  final String quote;
  int contentStart = 0;
  final bool triple;
  final bool raw;
  bool interpolated = false;

  // Brace depth of each open `${`; the innermost is last.
  final List<int> braces = [];
}

class _Masker {
  _Masker(this.source) : chars = source.codeUnits.toList();

  final String source;
  final List<int> chars;
  final List<(int, int, int)> strings = [];

  // Open strings, innermost last. An interpolation re-enters code mode while
  // its string stays on the stack, so `'${m['k']}'` nests correctly.
  final List<_StringFrame> stack = [];

  static const int _space = 0x20;
  static const int _newline = 0x0A;
  static const int _carriageReturn = 0x0D;

  void _blank(int i) {
    if (chars[i] != _newline && chars[i] != _carriageReturn) {
      chars[i] = _space;
    }
  }

  bool _at(int i, String text) => source.startsWith(text, i);

  bool _isIdentifierChar(int i) {
    if (i < 0 || i >= source.length) return false;
    final c = source.codeUnitAt(i);
    return (c >= 0x30 && c <= 0x39) ||
        (c >= 0x41 && c <= 0x5A) ||
        (c >= 0x61 && c <= 0x7A) ||
        c == 0x5F ||
        c == 0x24;
  }

  // Whether the lexer is in code: at top level, or inside a `${…}`.
  bool get _inCode => stack.isEmpty || stack.last.braces.isNotEmpty;

  MaskedSource run() {
    var i = 0;
    while (i < source.length) {
      i = _inCode ? _code(i) : _string(i);
    }
    return MaskedSource._(String.fromCharCodes(chars), source, strings);
  }

  // Handles code at [i] and returns where to continue.
  int _code(int i) {
    if (_at(i, '//')) {
      var end = i;
      while (end < source.length && source[end] != '\n') {
        _blank(end++);
      }
      return end;
    }
    if (_at(i, '/*')) return _blockComment(i);
    final raw =
        source[i] == 'r' &&
        !_isIdentifierChar(i - 1) &&
        (_at(i + 1, "'") || _at(i + 1, '"'));
    final quoteAt = raw ? i + 1 : i;
    final char = source[quoteAt];
    if (char == "'" || char == '"') {
      final triple = _at(quoteAt, char * 3);
      final contentStart = quoteAt + (triple ? 3 : 1);
      stack.add(
        _StringFrame(start: i, quote: char, triple: triple, raw: raw)
          ..contentStart = contentStart,
      );
      return contentStart;
    }
    if (stack.isNotEmpty) {
      final braces = stack.last.braces;
      if (char == '{') {
        braces.last++;
      } else if (char == '}') {
        if (braces.last == 0) {
          braces.removeLast();
        } else {
          braces.last--;
        }
      }
    }
    return i + 1;
  }

  // Dart block comments nest.
  int _blockComment(int start) {
    var depth = 0;
    var i = start;
    while (i < source.length) {
      if (_at(i, '/*') || _at(i, '*/')) {
        depth += source[i] == '/' ? 1 : -1;
        _blank(i);
        _blank(i + 1);
        i += 2;
        if (depth == 0) return i;
      } else {
        _blank(i++);
      }
    }
    return i;
  }

  // Handles string content at [i] and returns where to continue.
  int _string(int i) {
    final frame = stack.last;
    final closing = frame.triple ? frame.quote * 3 : frame.quote;
    if (_at(i, closing)) {
      stack.removeLast();
      final end = i + closing.length;
      if (!frame.interpolated) {
        strings.add((frame.start, frame.contentStart, i));
      }
      return end;
    }
    final char = source[i];
    // A single-quoted string can't span lines; recover instead of masking
    // the rest of a file the analyzer would reject anyway.
    if (!frame.triple && char == '\n') {
      stack.removeLast();
      return i;
    }
    if (!frame.raw && char == r'\') {
      _blank(i);
      if (i + 1 < source.length) _blank(i + 1);
      return i + 2;
    }
    if (!frame.raw && _at(i, r'${')) {
      frame
        ..interpolated = true
        ..braces.add(0);
      return i + 2;
    }
    if (!frame.raw && char == r'$') frame.interpolated = true;
    _blank(i);
    return i + 1;
  }
}

// Maps offsets to 1-based line numbers. Lines end at `\n`, so CRLF files
// count the same as LF files.
class _LineIndex {
  _LineIndex(this.source) {
    for (var i = 0; i < source.length; i++) {
      if (source.codeUnitAt(i) == 0x0A) _starts.add(i + 1);
    }
  }

  final String source;
  final List<int> _starts = [0];

  int lineOf(int offset) {
    var low = 0;
    var high = _starts.length - 1;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (_starts[mid] <= offset) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return low + 1;
  }

  String textOf(int line) {
    final start = _starts[line - 1];
    final end = line < _starts.length ? _starts[line] - 1 : source.length;
    return source.substring(start, end);
  }
}

/// Reads every `.dart` file under `<root>/lib/` into a map keyed by
/// package-relative path with forward slashes, sorted by path.
Map<String, String> readLibSources(String root) {
  final lib = Directory('$root${Platform.pathSeparator}lib');
  final files =
      lib
          .listSync(recursive: true, followLinks: false)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return {
    for (final file in files)
      'lib${file.path.substring(lib.path.length).replaceAll(r'\', '/')}': file
          .readAsStringSync(),
  };
}

/// Runs the scan and returns the process exit code.
///
/// [args] may hold the package root; without it the current directory is
/// used. Violations and the `N violations` summary go to [out], errors to
/// [err]. Both default to stdout and stderr so tests can capture them
/// without ending the process.
int run(List<String> args, {StringSink? out, StringSink? err}) {
  final output = out ?? stdout;
  final errors = err ?? stderr;

  if (args.length > 1) {
    errors.writeln(
      'Usage: dart run tool/check_design_tokens.dart [package-root]',
    );
    return exitInputError;
  }
  final root = args.isEmpty ? '.' : args.first;
  if (!Directory('$root${Platform.pathSeparator}lib').existsSync()) {
    errors.writeln(
      'No lib/ folder under $root. Run this from the package root.',
    );
    return exitInputError;
  }

  final Map<String, String> sources;
  try {
    sources = readLibSources(root);
  } on FileSystemException catch (error) {
    errors.writeln('Could not read lib/: ${error.message} ${error.path}');
    return exitInputError;
  }

  final violations = scanSources(sources)..forEach(output.writeln);
  // Always "violations", even for 1, so CI logs and scripts can match one
  // fixed string.
  output.writeln('${violations.length} violations');
  return violations.isEmpty ? exitPassed : exitViolations;
}

// Sets exitCode instead of calling exit() so buffered output, including the
// summary line, is flushed before the process ends in CI logs.
void main(List<String> args) {
  exitCode = run(args);
}
