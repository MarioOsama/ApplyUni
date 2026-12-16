import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_provisional_audit.dart';

const String auditHeader =
    '| id | source | description | owner | status | evidence | signoff |\n'
    '|---|---|---|---|---|---|---|\n';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('provisional_audit_test_');
  });

  tearDown(() {
    root.deleteSync(recursive: true);
  });

  void write(String path, String content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  void writeAudit(String body) => write(defaultAuditPath, body);

  AuditResult check() => checkProvisionalAudit(
    root: root,
    audit: File('${root.path}/$defaultAuditPath'),
  );

  group('marks', () {
    test('passes when a marked file is listed', () {
      write('lib/a.dart', '// ok\n// PROVISIONAL (spec 008 R2)\n');
      writeAudit(
        '$auditHeader| A-001 | 008 | lib/a.dart | Maro | '
        'open-blocks | | |\n',
      );
      final result = check();
      expect(result.passed, isTrue);
      expect(result.markedFiles.single.path, 'lib/a.dart');
      expect(result.markedFiles.single.line, 2);
    });

    test('a path only in prose is still unlisted', () {
      write('lib/a.dart', '// PROVISIONAL');
      writeAudit(
        'See lib/a.dart for details.\n\n$auditHeader'
        '| A-001 | 1 | other | Maro | open-blocks | | |\n'
        '\nlib/a.dart again, after the table.\n',
      );
      expect(check().unlistedFiles.single.path, 'lib/a.dart');
    });

    test('a path in a row description or evidence cell is listed', () {
      write('lib/a.dart', '// PROVISIONAL');
      write('lib/b.dart', '// PROVISIONAL');
      writeAudit(
        '$auditHeader'
        '| A-001 | 1 | lib/a.dart | Maro | open-blocks | | |\n'
        '| A-002 | 1 | d | Maro | resolved | `lib/b.dart` | |\n',
      );
      expect(check().passed, isTrue);
    });

    test('a path in a table without id/status/signoff is not listed', () {
      write('lib/a.dart', '// PROVISIONAL');
      writeAudit('| file | note |\n|---|---|\n| lib/a.dart | x |\n');
      expect(check().unlistedFiles.single.path, 'lib/a.dart');
    });

    test('fails naming the file and line when not listed', () {
      write('lib/b.dart', 'a\nb\n// PROVISIONAL\n');
      writeAudit(auditHeader);
      final result = check();
      expect(result.passed, isFalse);
      expect(result.unlistedFiles.single.path, 'lib/b.dart');
      expect(result.unlistedFiles.single.line, 3);

      final out = StringBuffer();
      expect(run([root.path], out: out), exitProblems);
      expect(out.toString(), contains('lib/b.dart:3'));
    });

    test('a file named *_PROVISIONAL.json must be listed', () {
      write('test/fixtures/api/x/mine_item_nulls_PROVISIONAL.json', '{}');
      writeAudit(auditHeader);
      final result = check();
      expect(
        result.unlistedFiles.single.path,
        'test/fixtures/api/x/mine_item_nulls_PROVISIONAL.json',
      );
      expect(result.unlistedFiles.single.line, isNull);

      writeAudit(
        '$auditHeader| A-002 | 008 | '
        'test/fixtures/api/x/mine_item_nulls_PROVISIONAL.json | Maro | '
        'open-blocks | | |\n',
      );
      expect(check().passed, isTrue);
    });

    test('is case-insensitive', () {
      write('android/app/src/main/x.xml', '<!-- Provisional -->');
      writeAudit(auditHeader);
      expect(check().unlistedFiles.single.path, 'android/app/src/main/x.xml');
    });

    test('ignores generated files', () {
      write('lib/a.g.dart', '// PROVISIONAL');
      write('lib/a.freezed.dart', '// PROVISIONAL');
      write('lib/l10n/app_localizations_en.dart', '// PROVISIONAL');
      writeAudit(auditHeader);
      expect(check().markedFiles, isEmpty);
    });

    test('ignores build, cache and plugin folders', () {
      for (final dir in [
        'android/app/build',
        'ios/Pods/X',
        'android/.gradle',
        'ios/Flutter/ephemeral',
        'lib/.dart_tool',
      ]) {
        write('$dir/f.txt', 'PROVISIONAL');
      }
      writeAudit(auditHeader);
      expect(check().markedFiles, isEmpty);
    });

    test('ignores files outside the scanned folders', () {
      write('docs/a.md', 'PROVISIONAL');
      write('test/a_test.dart', 'PROVISIONAL');
      writeAudit(auditHeader);
      expect(check().markedFiles, isEmpty);
    });

    test('skips binary content but still checks the name', () {
      File('${root.path}/ios/icon.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync([0xFF, 0xFE, ...'PROVISIONAL'.codeUnits, 0xC0]);
      writeAudit(auditHeader);
      expect(check().markedFiles, isEmpty);
    });
  });

  group('sign-off', () {
    test('fails an accepted row with an empty signoff, naming the id', () {
      writeAudit('$auditHeader| A-007 | 008 | d | Maro | accepted | e | |\n');
      final result = check();
      expect(result.unsignedRowIds, ['A-007']);
      final out = StringBuffer();
      expect(run([root.path], out: out), exitProblems);
      expect(out.toString(), contains('A-007'));
    });

    test('treats a dash as empty', () {
      writeAudit(
        '$auditHeader| A-008 | 008 | d | Maro | `accepted` | e | — |\n'
        '| A-009 | 008 | d | Maro | accepted | e | - |\n',
      );
      expect(check().unsignedRowIds, ['A-008', 'A-009']);
    });

    test('fails open-no-block without signoff, passes with it', () {
      writeAudit(
        '$auditHeader| A-010 | 1 | d | Maro | open-no-block | | |\n',
      );
      expect(check().unsignedRowIds, ['A-010']);
      writeAudit(
        '$auditHeader| A-010 | 1 | d | Maro | open-no-block | | '
        'Maro, 2026-12-15 |\n',
      );
      expect(check().passed, isTrue);
    });

    test('does not need a signoff for resolved or open-blocks', () {
      writeAudit(
        '$auditHeader| A-011 | 1 | d | Maro | resolved | e | |\n'
        '| A-012 | 1 | d | Maro | open-blocks | | |\n',
      );
      expect(check().passed, isTrue);
    });

    test('reads columns from the header and ignores other tables', () {
      writeAudit(
        '| name | status |\n|---|---|\n| x | accepted |\n\n'
        '| signoff | id | status |\n|---|---|---|\n'
        '| Maro, 2026-12-15 | A-020 | accepted |\n'
        '|  | A-021 | accepted |\n',
      );
      expect(check().unsignedRowIds, ['A-021']);
    });
  });

  group('run', () {
    test('fails clearly when the audit is missing', () {
      final err = StringBuffer();
      expect(run([root.path], err: err), exitInputError);
      expect(err.toString(), contains('Release audit not found'));
    });

    test('prints a one-line summary on success', () {
      write('lib/a.dart', '// PROVISIONAL');
      writeAudit(
        '$auditHeader| A-001 | 1 | lib/a.dart | Maro | '
        'open-blocks | | |\n',
      );
      final out = StringBuffer();
      expect(run([root.path], out: out), exitPassed);
      expect(
        out.toString().trim(),
        'PROVISIONAL audit: 1 files, all listed; 0 rows without sign-off',
      );
    });

    test('--audit points to another file', () {
      write('lib/a.dart', '// PROVISIONAL');
      write(
        'other.md',
        '$auditHeader| A-001 | 1 | lib/a.dart | Maro | open-blocks | | |\\n',
      );
      final out = StringBuffer();
      expect(run(['--audit=other.md', root.path], out: out), exitPassed);
    });

    test('rejects unknown options', () {
      expect(run(['--nope'], err: StringBuffer()), exitInputError);
    });
  });
}
