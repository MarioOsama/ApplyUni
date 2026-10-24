// The coverage gate CI runs after `flutter test --coverage`.
//
// It needs nothing beyond the SDK so CI can run it straight after the tests,
// with no extra `pub get` and no package that could drift from the pin.
//
// Usage: dart run tool/check_coverage.dart [path/to/lcov.info]
//
// Exit codes:
//   0  both totals meet the threshold
//   1  at least one total is below the threshold
//   2  the lcov file is missing or unreadable, or the arguments are wrong
import 'dart:convert';
import 'dart:io';

/// The minimum line coverage, in whole percent, each total must reach.
const int minimumCoveragePercent = 80;

/// The lcov file read when no path argument is given.
const String defaultLcovPath = 'coverage/lcov.info';

/// Exit code when both totals meet [minimumCoveragePercent].
const int exitPassed = 0;

/// Exit code when at least one total is below [minimumCoveragePercent].
const int exitBelowThreshold = 1;

// Kept apart from [exitBelowThreshold] so a broken pipeline (no coverage run,
// wrong path) is not mistaken for a real drop in coverage.
/// Exit code when the input cannot be read or parsed, or the arguments are
/// wrong.
const int exitInputError = 2;

/// Line coverage of a single source file.
class FileCoverage {
  /// Creates the coverage of [path], with [hit] of [found] lines executed.
  const FileCoverage({
    required this.path,
    required this.hit,
    required this.found,
  });

  /// The path relative to the package root, with forward slashes, for
  /// example `lib/core/network/dio_api_client.dart`.
  final String path;

  /// The number of instrumented lines that ran at least once.
  final int hit;

  /// The number of instrumented lines.
  final int found;
}

/// The files that count towards one coverage target, and their total.
class CoverageGroup {
  /// Creates a group from its [files], which should be sorted by path.
  CoverageGroup(this.files)
    : hit = files.fold(0, (sum, file) => sum + file.hit),
      found = files.fold(0, (sum, file) => sum + file.found);

  /// The files in this group, sorted by path.
  final List<FileCoverage> files;

  /// The number of executed lines across [files].
  final int hit;

  /// The number of instrumented lines across [files].
  final int found;

  // Integer arithmetic keeps the boundary exact: 799/1000 fails and
  // 800/1000 passes, with no floating-point rounding in between.
  /// Whether this group reaches [minimumCoveragePercent].
  ///
  /// A group with no instrumented lines passes, because there is nothing in
  /// it to leave untested.
  bool get passes => hit * 100 >= found * minimumCoveragePercent;

  /// The coverage formatted with one decimal place, for example `79.9 %`.
  ///
  /// The value is truncated, not rounded, so 7999/10000 shows as `79.9 %`
  /// next to FAIL instead of a misleading `80.0 %`. Do not switch this to
  /// `toStringAsFixed`. An empty group shows as `n/a`.
  String get percentLabel => formatPercent(hit, found);
}

/// The two coverage totals the constitution sets targets for.
class CoverageReport {
  /// Creates a report from its two groups.
  const CoverageReport({required this.domainData, required this.blocs});

  /// Domain and data layers, plus core's non-UI logic, without blocs,
  /// cubits and states.
  final CoverageGroup domainData;

  /// Every bloc and cubit under `lib/`.
  final CoverageGroup blocs;

  // Each total is checked on its own: a well-tested data layer must not be
  // able to hide untested blocs inside one combined number.
  /// Whether both totals reach [minimumCoveragePercent].
  bool get passes => domainData.passes && blocs.passes;
}

/// The coverage target a source file counts towards.
enum CoverageTarget {
  /// Domain, data and core non-UI logic.
  domainData,

  /// Blocs and cubits.
  blocs,

  /// Not counted towards either total.
  none,
}

/// The core folders that hold logic rather than UI, so they share the
/// domain + data target.
const Set<String> _coreLogicFolders = {
  'network',
  'error',
  'storage',
  'config',
  'l10n',
  'connectivity',
  'logging',
};

/// Prefixes whose files are generated or pure UI and count towards neither
/// total.
const List<String> _excludedPrefixes = [
  'lib/l10n/',
  'lib/core/theme/',
  'lib/core/widgets/',
];

/// Converts an lcov `SF:` path to a package-relative path with forward
/// slashes, or returns `null` when the file is not under `lib/`.
///
/// `flutter test --coverage` writes backslashes on Windows, and other tools
/// may write absolute paths, so both are reduced to the `lib/...` form the
/// rules match against.
String? normalizeSourcePath(String rawPath) {
  var path = rawPath.trim().replaceAll(r'\', '/');
  if (path.startsWith('./')) path = path.substring(2);
  if (path.startsWith('lib/')) return path;
  // The last `/lib/` is taken because a parent folder of the checkout may
  // itself be called `lib`; a `lib` folder inside the package's lib is not
  // expected.
  final libIndex = path.lastIndexOf('/lib/');
  if (libIndex == -1) return null;
  return path.substring(libIndex + 1);
}

/// Decides which total the file at [path] counts towards.
///
/// [path] must already be normalized by [normalizeSourcePath].
CoverageTarget classify(String path) {
  if (!path.startsWith('lib/') || !path.endsWith('.dart')) {
    return CoverageTarget.none;
  }
  if (path.endsWith('.g.dart') || path.endsWith('.freezed.dart')) {
    return CoverageTarget.none;
  }
  if (_excludedPrefixes.any(path.startsWith)) return CoverageTarget.none;

  final segments = path.split('/');
  final fileName = segments.last;
  if (fileName.endsWith('_cubit.dart') || fileName.endsWith('_bloc.dart')) {
    return CoverageTarget.blocs;
  }
  // States are mostly generated equality and copy code; counting them would
  // reward tests that only construct states.
  if (fileName.endsWith('_state.dart')) return CoverageTarget.none;

  final folders = segments.sublist(1, segments.length - 1);
  if (folders.length >= 2 && folders.first == 'features') {
    final inLayer = folders
        .skip(1)
        .any((folder) => folder == 'domain' || folder == 'data');
    if (inLayer) return CoverageTarget.domainData;
  }
  if (folders.length >= 2 &&
      folders.first == 'core' &&
      _coreLogicFolders.contains(folders[1])) {
    return CoverageTarget.domainData;
  }
  return CoverageTarget.none;
}

/// Parses [lcov] and returns the domain + data and blocs totals.
///
/// Lines are counted from the `DA:` entries rather than `LF:`/`LH:`, because
/// `DA:` is always present and lets duplicate records for the same file be
/// merged by line number: a line counts as hit when any record hit it.
///
/// Throws a [FormatException] when a `DA:` entry is malformed or appears
/// outside a record, so a corrupt file fails the gate instead of passing it.
CoverageReport computeCoverage(String lcov) {
  // Path -> line number -> whether any record executed that line.
  final linesByFile = <String, Map<int, bool>>{};
  Map<int, bool>? current;
  var lineNumber = 0;

  for (final rawLine in const LineSplitter().convert(lcov)) {
    lineNumber++;
    final line = rawLine.trim();
    if (line.startsWith('SF:')) {
      final path = normalizeSourcePath(line.substring(3)) ?? line.substring(3);
      current = linesByFile.putIfAbsent(path, () => <int, bool>{});
    } else if (line.startsWith('DA:')) {
      final lines = current;
      if (lines == null) {
        throw FormatException('DA entry outside a record', line, lineNumber);
      }
      final parts = line.substring(3).split(',');
      final number = parts.isEmpty ? null : int.tryParse(parts[0]);
      final count = parts.length < 2 ? null : int.tryParse(parts[1]);
      if (number == null || count == null) {
        throw FormatException('Malformed DA entry', line, lineNumber);
      }
      lines[number] = (lines[number] ?? false) || count > 0;
    } else if (line == 'end_of_record') {
      current = null;
    }
  }

  final domainData = <FileCoverage>[];
  final blocs = <FileCoverage>[];
  final entries = linesByFile.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  for (final MapEntry(key: path, value: lines) in entries) {
    final file = FileCoverage(
      path: path,
      hit: lines.values.where((hit) => hit).length,
      found: lines.length,
    );
    switch (classify(path)) {
      case CoverageTarget.domainData:
        domainData.add(file);
      case CoverageTarget.blocs:
        blocs.add(file);
      case CoverageTarget.none:
        break;
    }
  }
  return CoverageReport(
    domainData: CoverageGroup(domainData),
    blocs: CoverageGroup(blocs),
  );
}

/// Formats [hit] of [found] as a percentage truncated to one decimal place,
/// or `n/a` when [found] is zero.
String formatPercent(int hit, int found) {
  if (found == 0) return 'n/a';
  final tenths = hit * 1000 ~/ found;
  return '${tenths ~/ 10}.${tenths % 10} %';
}

/// Runs the gate and returns the process exit code.
///
/// [args] may hold one path to an lcov file; without it [defaultLcovPath] is
/// read. The report goes to [out] and errors to [err], which default to
/// stdout and stderr so tests can capture both without ending the process.
int run(List<String> args, {StringSink? out, StringSink? err}) {
  final output = out ?? stdout;
  final errors = err ?? stderr;

  if (args.length > 1) {
    errors.writeln('Usage: dart run tool/check_coverage.dart [lcov.info]');
    return exitInputError;
  }
  final lcovPath = args.isEmpty ? defaultLcovPath : args.first;
  final lcovFile = File(lcovPath);
  if (!lcovFile.existsSync()) {
    errors.writeln(
      'Coverage file not found: $lcovPath\n'
      'Run `flutter test --coverage` first to generate it.',
    );
    return exitInputError;
  }

  final CoverageReport report;
  try {
    report = computeCoverage(lcovFile.readAsStringSync());
  } on FileSystemException catch (error) {
    errors.writeln('Could not read $lcovPath: ${error.message}');
    return exitInputError;
  } on FormatException catch (error) {
    errors.writeln('Could not parse $lcovPath: ${error.message}');
    return exitInputError;
  }

  _writeGroup(output, 'Domain + data', report.domainData);
  _writeGroup(output, 'Blocs', report.blocs);
  output
    ..writeln('Totals (minimum $minimumCoveragePercent %):')
    ..writeln(_totalLine('Domain + data', report.domainData))
    ..writeln(_totalLine('Blocs', report.blocs))
    ..writeln(report.passes ? 'PASS' : 'FAIL');
  return report.passes ? exitPassed : exitBelowThreshold;
}

void _writeGroup(StringSink out, String title, CoverageGroup group) {
  out.writeln('$title (${group.files.length} files):');
  if (group.files.isEmpty) out.writeln('  (no files)');
  for (final file in group.files) {
    final percent = formatPercent(file.hit, file.found).padLeft(7);
    out.writeln('  $percent  ${file.hit}/${file.found}  ${file.path}');
  }
  out.writeln();
}

String _totalLine(String title, CoverageGroup group) {
  final verdict = group.passes ? 'pass' : 'FAIL';
  return '  $title: ${group.percentLabel} '
      '(${group.hit}/${group.found}) $verdict';
}

// Sets exitCode instead of calling exit() so buffered output, including the
// final PASS/FAIL line, is flushed before the process ends in CI logs.
void main(List<String> args) {
  exitCode = run(args);
}
