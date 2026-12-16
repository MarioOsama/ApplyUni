// The PROVISIONAL gate CI runs after the design-token check (spec 010, T007).
//
// A code or fixture mark saying "PROVISIONAL" means a reply or behaviour was
// never confirmed against the real backend. Spec 010 refuses to ship one that
// nobody has looked at, so every file carrying a mark must be named in the
// release audit, and an audit row that Maro accepted must carry his sign-off
// (contracts/release-audit-format.md, "Checks"). Like the other tools it needs
// nothing beyond the SDK, so CI runs it with no extra `pub get`.
//
// Usage:
//   dart run tool/check_provisional_audit.dart [--audit=<file>] [package-root]
//
// `package-root` defaults to the current directory. `--audit` defaults to
// `specs/010-release-readiness/release-audit.md` under the root, and a
// relative path is read from the root too.
//
// Exit codes:
//   0  every marked file is listed and every accepted row has a sign-off
//   1  at least one problem
//   2  the audit file or the root is missing, or the arguments are wrong
import 'dart:convert';
import 'dart:io';

/// Exit code when the audit is complete.
const int exitPassed = 0;

/// Exit code when a marked file is not listed or a row lacks its sign-off.
const int exitProblems = 1;

// Kept apart from [exitProblems] so a wrong working directory or a missing
// audit is not mistaken for a real finding.
/// Exit code when the audit file or the root is missing, or the arguments are
/// wrong.
const int exitInputError = 2;

/// The audit's path relative to the package root.
const String defaultAuditPath = 'specs/010-release-readiness/release-audit.md';

/// The folders searched for a mark, relative to the package root.
const List<String> scannedRoots = [
  'lib',
  'ios',
  'android',
  'test/fixtures',
];

/// Directory names never searched: build output, caches and plugin
/// checkouts, none of which are ours.
const Set<String> skippedDirectories = {
  'build',
  '.dart_tool',
  'Pods',
  '.gradle',
  'ephemeral',
};

/// Audit statuses that need a sign-off by Maro (data-model.md).
const Set<String> signoffStatuses = {'accepted', 'open-no-block'};

final RegExp _mark = RegExp('provisional', caseSensitive: false);

/// A file that carries a PROVISIONAL mark.
class MarkedFile {
  /// Creates a marked file at [path]; [line] is null when only the name
  /// says "provisional".
  const MarkedFile({required this.path, this.line});

  /// The path relative to the package root, with forward slashes.
  final String path;

  /// The 1-based line of the first mark in the content, or null when the
  /// content has none and the file is marked by its name only.
  final int? line;

  /// Where the mark is, for messages.
  String get location => line == null ? '$path (file name)' : '$path:$line';
}

/// The outcome of one audit check.
class AuditResult {
  /// Creates a result.
  const AuditResult({
    required this.markedFiles,
    required this.unlistedFiles,
    required this.unsignedRowIds,
  });

  /// Every file that carries a mark, listed or not.
  final List<MarkedFile> markedFiles;

  /// The marked files whose path the audit does not mention.
  final List<MarkedFile> unlistedFiles;

  /// The ids of rows whose status needs a sign-off and has none.
  final List<String> unsignedRowIds;

  /// Whether the audit is complete.
  bool get passed => unlistedFiles.isEmpty && unsignedRowIds.isEmpty;
}

/// Thrown when the audit file or the root cannot be used.
class AuditInputException implements Exception {
  /// Creates an input error with [message].
  const AuditInputException(this.message);

  /// What is wrong, ready to print.
  final String message;

  @override
  String toString() => message;
}

/// Whether the file at [path] (relative to the root, forward slashes) is
/// generated, and so cannot carry a hand-written mark.
bool isGenerated(String path) {
  final name = path.split('/').last;
  return name.endsWith('.g.dart') ||
      name.endsWith('.freezed.dart') ||
      (path.startsWith('lib/l10n/') &&
          name.startsWith('app_localizations') &&
          name.endsWith('.dart'));
}

/// Finds every marked file under [root].
///
/// A file counts when its name or its text mentions "provisional" in any
/// case. Files that are not valid UTF-8 are binary, so only their name is
/// checked. The result is sorted by path.
List<MarkedFile> findMarkedFiles(Directory root) {
  final found = <MarkedFile>[];
  final rootPath = _normalize(root.absolute.path);
  for (final scanned in scannedRoots) {
    final directory = Directory('$rootPath/$scanned');
    if (!directory.existsSync()) continue;
    for (final entity in directory.listSync(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is! File) continue;
      final relative = _normalize(entity.path).substring(rootPath.length + 1);
      final parts = relative.split('/');
      // Only directory parts: a file may be called `build`.
      if (parts.take(parts.length - 1).any(skippedDirectories.contains)) {
        continue;
      }
      if (isGenerated(relative)) continue;
      final line = _firstMarkLine(entity);
      final nameMarked = _mark.hasMatch(parts.last);
      if (line != null || nameMarked) {
        found.add(MarkedFile(path: relative, line: line));
      }
    }
  }
  return found..sort((a, b) => a.path.compareTo(b.path));
}

String _normalize(String path) => path.replaceAll(r'\', '/');

/// The 1-based line of the first mark in [file], or null for none or for a
/// file that is not UTF-8 text.
int? _firstMarkLine(File file) {
  final String text;
  try {
    text = utf8.decode(file.readAsBytesSync());
  } on FormatException {
    return null;
  } on FileSystemException {
    return null;
  }
  final match = _mark.firstMatch(text);
  if (match == null) return null;
  var line = 1;
  for (var i = 0; i < match.start; i++) {
    if (text.codeUnitAt(i) == 0x0A) line++;
  }
  return line;
}

/// Splits one markdown table line into trimmed cells, honouring `\|`.
List<String> splitTableRow(String line) {
  var text = line.trim();
  if (text.startsWith('|')) text = text.substring(1);
  if (text.endsWith('|') && !text.endsWith(r'\|')) {
    text = text.substring(0, text.length - 1);
  }
  final cells = <String>[];
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (char == r'\' && i + 1 < text.length && text[i + 1] == '|') {
      buffer.write('|');
      i++;
    } else if (char == '|') {
      cells.add(buffer.toString().trim());
      buffer.clear();
    } else {
      buffer.write(char);
    }
  }
  cells.add(buffer.toString().trim());
  return cells;
}

/// A status or sign-off cell without the markdown emphasis around it.
String _plain(String cell) =>
    cell.replaceAll('`', '').replaceAll('*', '').trim().toLowerCase();

bool _isSeparator(List<String> cells) => cells.every(
  (c) => c.isNotEmpty && RegExp(r'^:?-{3,}:?$').hasMatch(c),
);

/// Whether a sign-off [cell] is empty or only a dash.
bool isEmptySignoff(String cell) {
  final text = _plain(cell);
  return text.isEmpty || const {'-', '—', '–'}.contains(text);
}

/// One row of an audit table.
class AuditRow {
  /// Creates a row from its [id], [status], [signoff] cells and its [text].
  const AuditRow({
    required this.id,
    required this.status,
    required this.signoff,
    required this.text,
  });

  /// The id cell, without markdown emphasis.
  final String id;

  /// The status cell, lower-cased and without markdown emphasis.
  final String status;

  /// The signoff cell as written.
  final String signoff;

  /// The whole row as written, so a path in any cell is found.
  final String text;

  /// Whether the status needs a sign-off and the signoff cell has none.
  bool get missingSignoff =>
      signoffStatuses.contains(status) && isEmptySignoff(signoff);
}

/// Returns the rows of every audit table in [audit].
///
/// Only tables whose header has `id`, `status` and `signoff` columns are
/// read, and the column positions come from that header, so other tables
/// and a reordering of columns are both safe.
List<AuditRow> parseAuditRows(String audit) {
  final rows = <AuditRow>[];
  int? idColumn;
  int? statusColumn;
  int? signoffColumn;
  var inTable = false;
  for (final raw in const LineSplitter().convert(audit)) {
    if (!raw.trimLeft().startsWith('|')) {
      inTable = false;
      idColumn = statusColumn = signoffColumn = null;
      continue;
    }
    final cells = splitTableRow(raw);
    if (!inTable) {
      inTable = true;
      final names = cells.map(_plain).toList();
      final id = names.indexOf('id');
      final status = names.indexOf('status');
      final signoff = names.indexOf('signoff');
      if (id >= 0 && status >= 0 && signoff >= 0) {
        idColumn = id;
        statusColumn = status;
        signoffColumn = signoff;
      }
      continue;
    }
    if (idColumn == null || statusColumn == null || signoffColumn == null) {
      continue;
    }
    if (_isSeparator(cells)) continue;
    String at(int column) => column < cells.length ? cells[column] : '';
    final id = at(idColumn).replaceAll('`', '').replaceAll('*', '').trim();
    rows.add(
      AuditRow(
        id: id.isEmpty ? '(row without id)' : id,
        status: _plain(at(statusColumn)),
        signoff: at(signoffColumn),
        text: raw,
      ),
    );
  }
  return rows;
}

/// Runs the check on the package at [root] against the audit at [audit].
///
/// Throws [AuditInputException] when [root] or [audit] does not exist.
AuditResult checkProvisionalAudit({
  required Directory root,
  required File audit,
}) {
  if (!root.existsSync()) {
    throw AuditInputException('Package root not found: ${root.path}');
  }
  if (!audit.existsSync()) {
    throw AuditInputException(
      'Release audit not found: ${audit.path}. Every PROVISIONAL mark must '
      'be listed there (spec 010, T007).',
    );
  }
  final String text;
  try {
    text = utf8.decode(audit.readAsBytesSync());
  } on FormatException {
    throw AuditInputException('Release audit is not UTF-8: ${audit.path}');
  }
  final marked = findMarkedFiles(root);
  final rows = parseAuditRows(text);
  return AuditResult(
    markedFiles: marked,
    // A path in prose does not count: it has to sit in an item (a table row).
    unlistedFiles: marked
        .where((f) => !rows.any((row) => row.text.contains(f.path)))
        .toList(),
    unsignedRowIds: [
      for (final row in rows)
        if (row.missingSignoff) row.id,
    ],
  );
}

/// Runs the tool for [args] and returns the exit code.
///
/// Output goes to [out] and [err] (stdout and stderr by default) so tests
/// can read it.
int run(List<String> args, {StringSink? out, StringSink? err}) {
  final stdoutSink = out ?? stdout;
  final stderrSink = err ?? stderr;
  String? auditArgument;
  final positional = <String>[];
  for (final arg in args) {
    if (arg.startsWith('--audit=')) {
      auditArgument = arg.substring('--audit='.length);
    } else if (arg.startsWith('-')) {
      stderrSink.writeln('Unknown option: $arg');
      return exitInputError;
    } else {
      positional.add(arg);
    }
  }
  if (positional.length > 1) {
    stderrSink.writeln(
      'Usage: dart run tool/check_provisional_audit.dart '
      '[--audit=<file>] [package-root]',
    );
    return exitInputError;
  }
  final root = Directory(positional.isEmpty ? '.' : positional.single);
  final auditPath = auditArgument ?? defaultAuditPath;
  final audit = File(
    File(auditPath).isAbsolute ? auditPath : '${root.path}/$auditPath',
  );

  final AuditResult result;
  try {
    result = checkProvisionalAudit(root: root, audit: audit);
  } on AuditInputException catch (e) {
    stderrSink.writeln(e.message);
    return exitInputError;
  }

  for (final file in result.unlistedFiles) {
    stdoutSink.writeln(
      '${file.location}: PROVISIONAL mark not listed in the release audit',
    );
  }
  for (final id in result.unsignedRowIds) {
    stdoutSink.writeln(
      'Audit row $id: accepted or open-no-block without a '
      'sign-off',
    );
  }
  if (result.passed) {
    stdoutSink.writeln(
      'PROVISIONAL audit: ${result.markedFiles.length} files, all listed; '
      '0 rows without sign-off',
    );
    return exitPassed;
  }
  stdoutSink.writeln(
    'PROVISIONAL audit failed: ${result.unlistedFiles.length} of '
    '${result.markedFiles.length} files not listed; '
    '${result.unsignedRowIds.length} rows without sign-off',
  );
  return exitProblems;
}

// Sets exitCode instead of calling exit() so buffered output is flushed.
void main(List<String> args) {
  exitCode = run(args);
}
