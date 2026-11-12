// The comparison table's column widths (spec 006, C.1; Maro, 2026-11-12:
// fit the longest word): the pure widths, then the table at 360 pt and at
// 402 pt.
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_column_widths.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_header_cell.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_table_view.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/comparison_table.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';

const _style = TextStyle(fontSize: 14, fontWeight: FontWeight.w700);

double _word(
  String text, {
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) => CompareColumnWidths.widestWord(
  text,
  _style,
  scaler: TextScaler.linear(scale),
  direction: direction,
);

Programme _programme(int id, String name) => Programme(
  id: id,
  name: name,
  university: UniversityRef(id: id, name: 'University of Alpha $id'),
  level: const LevelRef(id: 6, name: 'Bachelor'),
  departmentId: 1,
  departmentName: 'COMPUTING',
  fee: '${id * 1000}',
  duration: const DurationYears(4),
  studyMode: 'Full-time',
  intakes: 'Sep',
);

const _names = [
  'Software Engineering',
  'Cloud Engineering',
  'Computing specialism in data',
];

void main() {
  group('widestWord', () {
    test('is the widest word, not the whole text', () {
      final whole = _word('Software Engineering');
      final engineering = _word('Engineering');
      final software = _word('Software');
      expect(whole, engineering);
      expect(engineering, greaterThan(software));
      expect(engineering, lessThan(_word('SoftwareEngineering')));
    });

    test('a no-break space does not separate words', () {
      expect(
        _word('Software Engineering'),
        greaterThan(_word('Engineering')),
      );
    });

    test('grows with the text scale and is a whole number', () {
      final one = _word('Programme');
      final large = _word('Programme', scale: 1.3);
      expect(large, greaterThan(one));
      expect(large, large.ceilToDouble());
    });

    test('measures the same in either direction', () {
      expect(
        _word('Programme', direction: TextDirection.rtl),
        _word('Programme'),
      );
    });

    test('an empty text asks for nothing', () {
      expect(_word(''), 0);
      expect(_word('   '), 0);
    });
  });

  group('CompareColumnWidths.fit', () {
    test('short content keeps the minimums and shares the room', () {
      final widths = CompareColumnWidths.fit(
        available: 0,
        labelMin: AppSizes.compareLabelWidth,
        columnMin: AppSizes.compareColumnMin,
        labelNeed: 40,
        columnNeeds: const [50, 60, 30],
      );
      expect(widths.label, 86);
      expect(widths.columns, [88, 88, 88]);
      expect(widths.total, 86 + 3 * 88);
    });

    test('with room to spare the columns are equal, as the frame draws', () {
      final widths = CompareColumnWidths.fit(
        available: 360,
        labelMin: 86,
        columnMin: 88,
        labelNeed: 70,
        columnNeeds: const [50, 60, 80],
      );
      expect(widths.label, 86);
      for (final column in widths.columns) {
        expect(column, closeTo((360 - 86) / 3, 0.001));
      }
      expect(widths.total, closeTo(360, 0.001));
    });

    test('a long word widens its column and the others keep their share', () {
      final widths = CompareColumnWidths.fit(
        available: 500,
        labelMin: 86,
        columnMin: 88,
        labelNeed: 70,
        columnNeeds: const [50, 140, 60],
      );
      expect(widths.columns[1], greaterThan(140));
      expect(widths.columns[0], greaterThanOrEqualTo(88));
      expect(widths.columns[2], greaterThanOrEqualTo(88));
      expect(widths.total, closeTo(500, 0.001));
    });

    test('too wide for the card: exactly what the words need', () {
      final widths = CompareColumnWidths.fit(
        available: 322,
        labelMin: 86,
        columnMin: 88,
        labelNeed: 110,
        columnNeeds: const [50, 140, 95],
      );
      expect(widths.label, 110);
      expect(widths.columns, [88, 140, 95]);
      expect(widths.total, 110 + 88 + 140 + 95);
    });

    test('no columns: only the label', () {
      final widths = CompareColumnWidths.fit(
        available: 300,
        labelMin: 86,
        columnMin: 88,
        labelNeed: 20,
        columnNeeds: const [],
      );
      expect(widths.label, 86);
      expect(widths.columns, isEmpty);
      expect(widths.total, 86);
    });
  });

  group('the table never splits a word', () {
    Future<void> pumpTable(
      WidgetTester tester, {
      required Locale locale,
      required Size size,
      required double scale,
      List<String> names = _names,
      double margin = 0,
    }) async {
      final l10n = lookupAppLocalizations(locale);
      final programmes = [
        for (var i = 0; i < names.length; i++)
          ComparedProgramme(programme: _programme(i + 1, names[i])),
      ];
      final table = ComparisonTable(
        programmes: [for (final entry in programmes) entry.programme],
        l10n: l10n,
        locale: locale,
      );
      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: margin),
            child: CompareTableView(
              programmes: programmes,
              table: table,
              onOpen: (_) {},
              onRemove: (_) {},
            ),
          ),
        ),
        locale: locale,
        size: size,
        textScale: scale,
      );
    }

    // Every text of the table but the headers' (which end in an ellipsis
    // by design) fits its words on whole lines: at most one line per word.
    void expectNoBrokenWord(WidgetTester tester) {
      final texts = find.descendant(
        of: find.byType(CompareTableView),
        matching: find.byType(Text),
      );
      final header = find.descendant(
        of: find.byType(CompareHeaderCell),
        matching: find.byType(Text),
      );
      final skipped = header.evaluate().map((e) => e.widget).toSet();
      var checked = 0;
      for (final element in texts.evaluate()) {
        final text = element.widget as Text;
        if (skipped.contains(text)) continue;
        final paragraph = element.renderObject! as RenderParagraph;
        final shown = text.data ?? text.textSpan!.toPlainText();
        final words = shown
            .split(RegExp('[ \t\n\r]+'))
            .where((w) => w.isNotEmpty)
            .length;
        final scaler = MediaQuery.textScalerOf(element);
        final oneLine = TextPainter(
          text: TextSpan(text: 'Xg', style: text.style),
          textScaler: scaler,
          textDirection: Directionality.of(element),
        )..layout();
        final lines = (paragraph.size.height / oneLine.height).round();
        expect(
          lines,
          lessThanOrEqualTo(words),
          reason: '"$shown" is on $lines lines but has $words words',
        );
        checked++;
      }
      expect(checked, greaterThan(10));
    }

    for (final locale in ComponentLayout.locales) {
      for (final scale in [1.0, ComponentLayout.largeTextScale]) {
        testWidgets(
          '360 x 640, scale $scale, ${locale.languageCode}',
          (tester) async {
            await pumpTable(
              tester,
              locale: locale,
              size: ComponentLayout.smallSize,
              scale: scale,
            );
            expectNoBrokenWord(tester);
          },
        );
      }
    }

    testWidgets('the label column is as wide as its longest label needs', (
      tester,
    ) async {
      await pumpTable(
        tester,
        locale: const Locale('en'),
        size: ComponentLayout.smallSize,
        scale: ComponentLayout.largeTextScale,
      );
      final first = tester.getRect(find.byType(CompareHeaderCell).first);
      final label = tester.getRect(
        find.text(lookupAppLocalizations(const Locale('en')).compareRowFee),
      );
      // The label is inside the column and the programmes start after it.
      expect(label.right, lessThanOrEqualTo(first.left));
    });

    // The label column is 95 and the three columns 88, so the 360 pt card
    // has 1 pt of slack: both languages must keep it at the frame's size.
    for (final locale in ComponentLayout.locales) {
      testWidgets(
        'at 402, as in the frame, three columns still fit, '
        '${locale.languageCode}',
        (tester) async {
          await pumpTable(
            tester,
            locale: locale,
            size: ComponentLayout.designSize,
            scale: 1,
            names: ['Law', 'Art', 'Law'],
            // The page keeps 20 at each side, so the card holds 360 inside
            // its hairline border.
            margin: 20,
          );
          expect(
            tester
                .state<ScrollableState>(
                  find.byType(Scrollable).last,
                )
                .position
                .maxScrollExtent,
            0,
          );
          final rects = [
            for (final element in find.byType(CompareHeaderCell).evaluate())
              tester.getRect(find.byWidget(element.widget)),
          ];
          // The label column is as wide as "Programme" needs, 86 plus a few.
          // It sits at the start: left in English, right in Arabic.
          final label = locale.languageCode == 'ar'
              ? 402 - 20 - 1 - rects[0].right
              : rects[0].left - 20 - 1;
          expect(label, inInclusiveRange(AppSizes.compareLabelWidth, 100));
          expect(rects[0].width, closeTo(rects[1].width, 0.01));
          expect(rects[1].width, closeTo(rects[2].width, 0.01));
          expect(
            rects[0].width,
            greaterThanOrEqualTo(AppSizes.compareColumnMin),
          );
        },
      );
    }
  });
}
