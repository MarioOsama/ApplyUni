import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_design_tokens.dart';

/// A widget file outside every allow-list, used when the path doesn't matter.
const String widgetPath = 'lib/features/demo/presentation/widgets/demo.dart';

/// Joins [lines] with `\n`, so line N of the source is `lines[N - 1]`.
String source(List<String> lines) => lines.join('\n');

/// Scans [code] as the file at [path] and returns `rule number:line` for
/// each violation, for compact assertions.
List<String> hits(String code, {String path = widgetPath}) => scanSources({
  path: code,
}).map((v) => '${v.rule.number}:${v.line}').toList();

void main() {
  group('isScanned', () {
    test('scans Dart files under lib/', () {
      expect(isScanned('lib/main_dev.dart'), isTrue);
      expect(isScanned('lib/core/widgets/app_scaffold.dart'), isTrue);
      expect(isScanned('lib/app/dev/gallery/gallery_page.dart'), isTrue);
    });

    test('skips the theme, l10n, generated and non-lib files', () {
      for (final path in [
        'lib/core/theme/app_colors.dart',
        'lib/l10n/app_localizations.dart',
        'lib/core/error/failures.freezed.dart',
        'lib/features/a/data/models/a_model.g.dart',
        'test/core/theme/app_colors_test.dart',
        'tool/check_coverage.dart',
        'lib/l10n/app_en.arb',
      ]) {
        expect(isScanned(path), isFalse, reason: path);
      }
    });

    test('does not flag literals in out-of-scope files', () {
      const literal = 'const c = Color(0xFF000000); final s = 16.w;';
      expect(
        scanSources({
          'lib/core/theme/app_colors.dart': literal,
          'lib/l10n/app_localizations_en.dart': literal,
          'lib/core/error/failures.freezed.dart': literal,
          'lib/features/a/data/models/a_model.g.dart': literal,
        }),
        isEmpty,
      );
    });
  });

  group('rule 1, literal colors', () {
    test('flags Color(0x…) and Colors.x', () {
      expect(hits('const c = Color(0xFF112233);'), ['1:1']);
      expect(hits('const c = Color(\n  0xFF112233,\n);'), ['1:1']);
      expect(hits(source(['', 'final c = Colors.red;'])), ['1:2']);
      expect(hits('final c = material.Colors.white;'), ['1:1']);
    });

    test('allows Colors.transparent, AppColors.x and Color.r', () {
      expect(
        hits(
          source([
            'final a = Colors.transparent;',
            'final b = AppColors.navy;',
            'final c = context.appColors.surface;',
            'final d = color.r;',
            'final e = Colors.transparentish;',
          ]),
        ),
        ['1:5'],
        reason: 'only the exact Colors.transparent is allowed',
      );
    });
  });

  group('rule 2, literal font sizes', () {
    test('flags fontSize followed by a numeric literal', () {
      expect(hits('const s = TextStyle(fontSize: 16);'), ['2:1']);
      expect(hits('const s = TextStyle(fontSize: 14.5);'), ['2:1']);
      expect(
        hits(source(['const s = TextStyle(', '  fontSize:', '    18,', ');'])),
        ['2:3'],
        reason: 'the line of the literal is reported',
      );
    });

    test('allows a token or variable', () {
      expect(
        hits(
          source([
            'final a = TextStyle(fontSize: textTheme.body.fontSize);',
            'final b = TextStyle(fontSize: size);',
            'final c = style.copyWith(fontSize: AppTypography.size16);',
          ]),
        ),
        isEmpty,
      );
    });
  });

  group('rule 3, layout literals', () {
    test('flags literals in EdgeInsets*, across lines', () {
      expect(hits('const p = EdgeInsets.all(16);'), ['3:1']);
      expect(
        hits(
          source([
            'const p = EdgeInsetsDirectional.symmetric(',
            '  horizontal: AppSpacing.md,',
            '  vertical: 12,',
            ');',
          ]),
        ),
        ['3:3'],
      );
      expect(
        hits('const p = EdgeInsets.fromLTRB(1, 0, 2, 0);'),
        ['3:1', '3:1'],
      );
    });

    test('flags literals in BorderRadius* and Radius.circular once', () {
      expect(hits('final r = BorderRadius.circular(12);'), ['3:1']);
      expect(
        hits(
          source([
            'final r = BorderRadiusDirectional.only(',
            '  topStart: Radius.circular(8),',
            ');',
          ]),
        ),
        ['3:2'],
        reason: 'a literal inside both calls is reported once',
      );
      expect(hits('const r = Radius.circular(4);'), ['3:1']);
    });

    test('flags literals in BoxConstraints(', () {
      expect(hits('const c = BoxConstraints(minHeight: 48);'), ['3:1']);
    });

    test('flags SizedBox width and height literals only', () {
      expect(hits('const s = SizedBox(width: 16);'), ['3:1']);
      expect(
        hits(
          source([
            'const s = SizedBox(',
            "  child: Text('a', maxLines: 2),",
            '  height: 8.5,',
            ');',
          ]),
        ),
        ['3:3'],
        reason: 'maxLines inside the child is not a size',
      );
    });

    test('flags arithmetic on a token', () {
      expect(hits('final p = EdgeInsets.all(AppSpacing.lg * 2);'), ['3:1']);
    });

    test('allows 0, double.infinity, tokens and other calls', () {
      expect(
        hits(
          source([
            'const a = EdgeInsets.all(0);',
            'const b = EdgeInsetsDirectional.only(start: 0.0, end: 0);',
            'const c = BoxConstraints(maxWidth: double.infinity);',
            'final d = EdgeInsets.all(AppSpacing.s16);',
            'final e = SizedBox(width: AppSizes.minTapTarget);',
            'const f = SizedBox.shrink();',
            'const g = EdgeInsets.zero;',
            'final h = BorderRadius.all(Radius.circular(AppRadii.r12));',
            'final i = Text(label, maxLines: 2);',
            'final j = BorderRadius.circular(0x0);',
          ]),
        ),
        isEmpty,
      );
    });
  });

  group('rule 4, ScreenUtil extensions on literals', () {
    test('flags .w, .h, .r and .sp on a numeric literal', () {
      expect(
        hits(
          source([
            'final a = width(16.w);',
            'final b = height(8.h);',
            'final c = radius(24.r);',
            'final d = size(1.5.sp);',
          ]),
        ),
        ['4:1', '4:2', '4:3', '4:4'],
      );
    });

    test('allows Color.r, a 1.3 text scale and identifiers', () {
      expect(
        hits(
          source([
            'final a = color.r;',
            'final b = TextScaler.linear(1.3);',
            'final c = size.width;',
            'final d = AppSpacing.s16.width;',
            'final e = 16.width;',
          ]),
        ),
        isEmpty,
      );
    });

    test('also counts as a layout literal inside EdgeInsets', () {
      expect(hits('final p = EdgeInsets.all(16.w);'), ['3:1', '4:1']);
    });
  });

  group('rule 5, ScreenUtil import', () {
    const screenUtil =
        "import 'package:flutter_screenutil/flutter_screenutil.dart';";

    test('flags the import in a widget', () {
      expect(hits(screenUtil), ['5:1']);
      expect(
        hits("export 'package:flutter_screenutil/flutter_screenutil.dart';"),
        ['5:1'],
      );
    });

    test('allows it in app.dart, and ignores comments and look-alikes', () {
      expect(hits(screenUtil, path: 'lib/app/app.dart'), isEmpty);
      expect(hits('// $screenUtil'), isEmpty);
      expect(
        hits("import 'package:flutter_screenutil_extra/a.dart';"),
        isEmpty,
      );
    });
  });

  group('rule 6, dev-code imports', () {
    const devImport = "import 'package:apply_uni_app/app/dev/dev_routes.dart';";
    const routerPath = 'lib/app/router/app_router.dart';

    test('flags package imports and exports outside the dev boundary', () {
      expect(hits(devImport, path: routerPath), ['6:1']);
      expect(
        hits(
          source([
            "import 'package:flutter/widgets.dart';",
            "export 'package:apply_uni_app/app/dev/gallery/gallery.dart';",
          ]),
        ),
        ['6:2'],
      );
    });

    test('flags relative imports that resolve into lib/app/dev/', () {
      expect(hits("import '../dev/x.dart';", path: routerPath), ['6:1']);
      expect(
        hits("import 'app/dev/x.dart';", path: 'lib/main_prod.dart'),
        ['6:1'],
      );
    });

    test('flags a conditional import alternative', () {
      expect(
        hits(
          source([
            "import 'package:apply_uni_app/app/stub.dart'",
            "    if (dart.library.io) 'package:apply_uni_app/app/dev/x.dart';",
          ]),
        ),
        ['6:2'],
      );
    });

    test('allows main_dev.dart and lib/app/dev/ itself', () {
      expect(hits(devImport, path: 'lib/main_dev.dart'), isEmpty);
      expect(hits(devImport, path: 'lib/app/dev/dev_tools_page.dart'), isEmpty);
      expect(
        hits(
          "import '../dev_routes.dart';",
          path: 'lib/app/dev/gallery/g.dart',
        ),
        isEmpty,
      );
    });

    test('ignores comments, strings and look-alike folders', () {
      expect(
        hits(
          source([
            '// $devImport',
            '/* $devImport */',
            "import 'package:apply_uni_app/app/devtools/x.dart';",
            "import 'package:apply_uni_app/app/dev.dart';",
            "import '../devtools/x.dart';",
            "const s = 'package:apply_uni_app/app/dev/x.dart';",
          ]),
          path: routerPath,
        ),
        isEmpty,
      );
    });
  });

  group('rule 7, plumage', () {
    const plumage = 'final a = AppColors.plumage3;';

    test('flags plumage in another widget file', () {
      expect(hits(plumage), ['7:1']);
      expect(
        hits(
          'final b = context.appColors.plumage;',
          path: 'lib/core/widgets/app_card.dart',
        ),
        ['7:1'],
      );
    });

    test('allows the tracker, apricot, gallery and theme files', () {
      for (final path in [
        'lib/core/widgets/app_progress_segments.dart',
        'lib/core/widgets/app_tracker_timeline.dart',
        'lib/core/widgets/app_status_chip.dart',
        'lib/core/widgets/app_notification_row.dart',
        'lib/app/dev/gallery/colors_section.dart',
      ]) {
        expect(hits(plumage, path: path), isEmpty, reason: path);
      }
    });

    test('allows only the listed files, not the same name elsewhere', () {
      expect(
        hits(plumage, path: 'lib/features/apply/app_status_chip.dart'),
        ['7:1'],
      );
      expect(hits(plumage, path: 'lib/app/dev/dev_tools_page.dart'), ['7:1']);
    });

    test('ignores comments, strings and identifiers that only contain it', () {
      expect(
        hits(
          source([
            '/// Uses AppColors.plumage1 for the tracker.',
            "const label = 'plumage';",
            'final a = notplumage;',
          ]),
        ),
        isEmpty,
      );
    });
  });

  group('masking', () {
    test('ignores doc comments, block comments and strings', () {
      expect(
        hits(
          source([
            '/// Pads by `16.w` and avoids `Colors.red` (fontSize: 14).',
            '/* EdgeInsets.all(8) /* nested Color(0xFF000000) */ 16.w */',
            "const a = 'Colors.red 16.w EdgeInsets.all(8)';",
            'const b = """',
            'Color(0xFF000000) SizedBox(width: 4)',
            '""";',
            r"const c = r'\Colors.red';",
          ]),
        ),
        isEmpty,
      );
    });

    test(r'keeps code inside ${…} interpolation', () {
      expect(hits(r"final s = '${Colors.red}';"), ['1:1']);
      expect(hits(r"final s = '$plumage';"), isEmpty);
    });

    test('resyncs after tricky strings and comments', () {
      expect(
        hits(
          source([
            r"final a = '${m['k']} \' /* not a comment';",
            "const url = 'http://x.dev';",
            r'const raw = r"C:\dir\";',
            "const t = '''it's",
            "multi'line''';",
            '/* a /* b */ still a comment */',
            'final c = Colors.red;',
          ]),
        ),
        ['1:7'],
      );
    });

    test('counts lines in CRLF files', () {
      expect(
        hits('// first\r\n\r\nfinal c = Colors.red;\r\n'),
        ['1:3'],
      );
    });

    test('keeps every offset and line break', () {
      const code = "/* a\nb */ final s = 'x\\ny'; // c\n";
      final masked = MaskedSource.parse(code).code;
      expect(masked.length, code.length);
      expect('\n'.allMatches(masked).length, '\n'.allMatches(code).length);
      expect(masked, contains('final s ='));
      expect(masked, isNot(contains('x')));
    });
  });

  group('scanSources', () {
    test('sorts by path, line and rule, and normalises backslashes', () {
      final violations = scanSources({
        r'lib\b.dart': 'final c = Colors.red;',
        'lib/a.dart': source(['', 'final s = 16.w;', 'final c = Colors.red;']),
      });
      expect(
        violations.map((v) => '${v.path}:${v.line}').toList(),
        ['lib/a.dart:2', 'lib/a.dart:3', 'lib/b.dart:1'],
      );
      expect(violations.first.snippet, 'final s = 16.w;');
      expect(violations.first.toString(), startsWith('lib/a.dart:2: rule 4'));
    });
  });

  group('run', () {
    late Directory tempDir;
    late StringBuffer out;
    late StringBuffer err;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('check_design_tokens');
      out = StringBuffer();
      err = StringBuffer();
    });

    tearDown(() => tempDir.deleteSync(recursive: true));

    void writeFile(String relativePath, String contents) {
      File('${tempDir.path}/$relativePath')
        ..createSync(recursive: true)
        ..writeAsStringSync(contents);
    }

    test('returns 0 and prints 0 violations on clean code', () {
      writeFile('lib/app/app.dart', 'final c = AppColors.navy;');
      writeFile('lib/core/theme/app_colors.dart', 'const c = Color(0xFF0);');

      final code = run([tempDir.path], out: out, err: err);

      expect(code, exitPassed);
      expect(err.toString(), isEmpty);
      expect(out.toString().trim(), '0 violations');
    });

    test('returns 1 and prints each violation with file:line', () {
      writeFile('lib/features/a/a.dart', source(['', 'final s = 16.w;']));
      writeFile('lib/core/widgets/b.dart', 'final c = Colors.red;');

      final code = run([tempDir.path], out: out, err: err);

      expect(code, exitViolations);
      final report = out.toString();
      expect(report, contains('lib/core/widgets/b.dart:1: rule 1'));
      expect(report, contains('lib/features/a/a.dart:2: rule 4'));
      expect(report, isNot(contains(r'\')));
      expect(report.trimRight(), endsWith('2 violations'));
    });

    test('returns 2 when lib/ is missing', () {
      final code = run([tempDir.path], out: out, err: err);

      expect(code, exitInputError);
      expect(err.toString(), contains('No lib/ folder'));
      expect(out.toString(), isEmpty);
    });

    test('returns 2 on too many arguments', () {
      final code = run(['a', 'b'], out: out, err: err);

      expect(code, exitInputError);
      expect(err.toString(), contains('Usage'));
    });
  });
}
