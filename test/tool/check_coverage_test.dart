import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_coverage.dart';

/// Builds one lcov record for [path] with [hit] of [found] lines executed.
String record(String path, {required int hit, required int found}) {
  final buffer = StringBuffer()..writeln('SF:$path');
  for (var line = 1; line <= found; line++) {
    buffer.writeln('DA:$line,${line <= hit ? 1 : 0}');
  }
  buffer
    ..writeln('LF:$found')
    ..writeln('LH:$hit')
    ..writeln('end_of_record');
  return buffer.toString();
}

List<String> pathsOf(CoverageGroup group) =>
    group.files.map((file) => file.path).toList();

void main() {
  group('classify', () {
    test('puts feature domain and data files in domain + data', () {
      expect(
        classify('lib/features/auth/domain/usecases/login_usecase.dart'),
        CoverageTarget.domainData,
      );
      expect(
        classify('lib/features/auth/data/models/user_model.dart'),
        CoverageTarget.domainData,
      );
    });

    test('puts core non-UI logic in domain + data', () {
      for (final folder in [
        'network',
        'error',
        'storage',
        'config',
        'l10n',
        'connectivity',
        'logging',
      ]) {
        expect(
          classify('lib/core/$folder/x.dart'),
          CoverageTarget.domainData,
          reason: folder,
        );
      }
    });

    test('puts cubits and blocs in blocs only', () {
      expect(
        classify('lib/core/l10n/locale_cubit.dart'),
        CoverageTarget.blocs,
      );
      expect(
        classify('lib/features/auth/presentation/bloc/auth_bloc.dart'),
        CoverageTarget.blocs,
      );
      expect(
        classify('lib/features/auth/data/sync_cubit.dart'),
        CoverageTarget.blocs,
      );
    });

    test('ignores states, generated, UI and unlisted files', () {
      for (final path in [
        'lib/core/connectivity/connectivity_state.dart',
        'lib/features/auth/domain/entities/user.freezed.dart',
        'lib/features/auth/data/models/user_model.g.dart',
        'lib/core/widgets/x.dart',
        'lib/core/theme/app_colors.dart',
        'lib/l10n/app_localizations.dart',
        'lib/features/not_found/presentation/pages/not_found_page.dart',
        'lib/core/usecase/usecase.dart',
        'lib/app/di/injection.dart',
      ]) {
        expect(classify(path), CoverageTarget.none, reason: path);
      }
    });
  });

  group('normalizeSourcePath', () {
    test('keeps a relative lib path', () {
      expect(
        normalizeSourcePath('lib/core/network/a.dart'),
        'lib/core/network/a.dart',
      );
    });

    test('converts Windows backslashes', () {
      expect(
        normalizeSourcePath(r'lib\core\network\a.dart'),
        'lib/core/network/a.dart',
      );
    });

    test('strips everything before lib in absolute paths', () {
      expect(
        normalizeSourcePath('/home/runner/work/x/x/lib/core/network/a.dart'),
        'lib/core/network/a.dart',
      );
      expect(
        normalizeSourcePath(r'D:\projects\app\lib\core\network\a.dart'),
        'lib/core/network/a.dart',
      );
    });

    test('returns null outside lib', () {
      expect(normalizeSourcePath('test/helpers/fake.dart'), isNull);
    });
  });

  group('computeCoverage', () {
    test('sorts files into the right group', () {
      final report = computeCoverage(
        [
          record('lib/core/l10n/locale_cubit.dart', hit: 1, found: 1),
          record('lib/core/l10n/set_language_usecase.dart', hit: 1, found: 1),
          record(
            'lib/core/connectivity/connectivity_state.dart',
            hit: 0,
            found: 5,
          ),
          record('lib/features/a/data/a_model.freezed.dart', hit: 0, found: 5),
          record('lib/core/widgets/x.dart', hit: 0, found: 5),
          record(
            'lib/features/not_found/presentation/pages/not_found_page.dart',
            hit: 0,
            found: 5,
          ),
        ].join(),
      );

      expect(pathsOf(report.domainData), [
        'lib/core/l10n/set_language_usecase.dart',
      ]);
      expect(pathsOf(report.blocs), ['lib/core/l10n/locale_cubit.dart']);
      expect(report.passes, isTrue);
    });

    test('fails domain + data at 79.9 %', () {
      final report = computeCoverage(
        record('lib/core/network/a.dart', hit: 799, found: 1000),
      );

      expect(report.domainData.passes, isFalse);
      expect(report.domainData.percentLabel, '79.9 %');
      expect(report.passes, isFalse);
    });

    test('passes domain + data at exactly 80.0 %', () {
      final report = computeCoverage(
        record('lib/core/network/a.dart', hit: 800, found: 1000),
      );

      expect(report.domainData.passes, isTrue);
      expect(report.domainData.percentLabel, '80.0 %');
      expect(report.passes, isTrue);
    });

    test('truncates the label so a failing total never reads 80.0 %', () {
      final report = computeCoverage(
        record('lib/core/network/a.dart', hit: 7999, found: 10000),
      );

      expect(report.domainData.passes, isFalse);
      expect(report.domainData.percentLabel, '79.9 %');
    });

    test('fails when blocs are low even if domain + data is high', () {
      final report = computeCoverage(
        [
          record('lib/core/network/a.dart', hit: 95, found: 100),
          record('lib/core/l10n/locale_cubit.dart', hit: 70, found: 100),
        ].join(),
      );

      expect(report.domainData.passes, isTrue);
      expect(report.blocs.passes, isFalse);
      expect(report.passes, isFalse);
    });

    test('passes an empty group', () {
      final report = computeCoverage(
        record('lib/core/network/a.dart', hit: 9, found: 10),
      );

      expect(report.blocs.files, isEmpty);
      expect(report.blocs.found, 0);
      expect(report.blocs.passes, isTrue);
      expect(report.blocs.percentLabel, 'n/a');
      expect(report.passes, isTrue);
      expect(computeCoverage('').passes, isTrue);
    });

    test('reads Windows backslash paths', () {
      final report = computeCoverage(
        [
          record(r'lib\core\network\a.dart', hit: 1, found: 2),
          record(r'lib\core\l10n\locale_cubit.dart', hit: 2, found: 2),
          record(r'lib\core\widgets\x.dart', hit: 0, found: 2),
        ].join(),
      );

      expect(pathsOf(report.domainData), ['lib/core/network/a.dart']);
      expect(pathsOf(report.blocs), ['lib/core/l10n/locale_cubit.dart']);
    });

    test('reads CRLF line endings', () {
      final lcov = record(
        'lib/core/network/a.dart',
        hit: 3,
        found: 4,
      ).replaceAll('\n', '\r\n');

      final report = computeCoverage(lcov);

      expect(report.domainData.hit, 3);
      expect(report.domainData.found, 4);
    });

    test('merges duplicate records of the same file by line', () {
      const lcov =
          'SF:lib/core/network/a.dart\n'
          'DA:1,1\nDA:2,0\nDA:3,0\n'
          'end_of_record\n'
          r'SF:lib\core\network\a.dart'
          '\n'
          'DA:1,0\nDA:2,4\nDA:3,0\n'
          'end_of_record\n';

      final report = computeCoverage(lcov);

      expect(report.domainData.files, hasLength(1));
      expect(report.domainData.hit, 2);
      expect(report.domainData.found, 3);
    });

    test('rejects a malformed DA entry', () {
      expect(
        () => computeCoverage('SF:lib/core/network/a.dart\nDA:x,1\n'),
        throwsFormatException,
      );
    });
  });

  group('run', () {
    late Directory tempDir;
    late StringBuffer out;
    late StringBuffer err;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('check_coverage_test');
      out = StringBuffer();
      err = StringBuffer();
    });

    tearDown(() => tempDir.deleteSync(recursive: true));

    String writeLcov(String contents) {
      final file = File('${tempDir.path}${Platform.pathSeparator}lcov.info')
        ..writeAsStringSync(contents);
      return file.path;
    }

    test('returns 0 and prints PASS when both totals pass', () {
      final path = writeLcov(
        [
          record('lib/core/network/a.dart', hit: 9, found: 10),
          record('lib/core/l10n/locale_cubit.dart', hit: 8, found: 10),
        ].join(),
      );

      final code = run([path], out: out, err: err);

      expect(code, exitPassed);
      expect(err.toString(), isEmpty);
      final report = out.toString();
      expect(report, contains('9/10  lib/core/network/a.dart'));
      expect(report, contains('Domain + data: 90.0 % (9/10) pass'));
      expect(report, contains('Blocs: 80.0 % (8/10) pass'));
      expect(report.trimRight(), endsWith('PASS'));
    });

    test('returns 1 and prints FAIL when a total is below 80 %', () {
      final path = writeLcov(
        [
          record('lib/core/network/a.dart', hit: 95, found: 100),
          record('lib/core/l10n/locale_cubit.dart', hit: 70, found: 100),
        ].join(),
      );

      final code = run([path], out: out, err: err);

      expect(code, exitBelowThreshold);
      expect(out.toString(), contains('Blocs: 70.0 % (70/100) FAIL'));
      expect(out.toString().trimRight(), endsWith('FAIL'));
    });

    test('returns 2 with a clear error when lcov.info is missing', () {
      final missing = '${tempDir.path}${Platform.pathSeparator}lcov.info';

      final code = run([missing], out: out, err: err);

      expect(code, exitInputError);
      expect(err.toString(), contains('Coverage file not found'));
      expect(err.toString(), contains('flutter test --coverage'));
      expect(out.toString(), isEmpty);
    });

    test('returns 2 when lcov.info is malformed', () {
      final path = writeLcov('SF:lib/core/network/a.dart\nDA:1\n');

      final code = run([path], out: out, err: err);

      expect(code, exitInputError);
      expect(err.toString(), contains('Could not parse'));
    });

    test('returns 2 on too many arguments', () {
      final code = run(['a', 'b'], out: out, err: err);

      expect(code, exitInputError);
      expect(err.toString(), contains('Usage'));
    });
  });
}
