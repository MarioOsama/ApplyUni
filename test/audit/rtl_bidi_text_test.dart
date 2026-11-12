/// RTL and bidi audit, part 1: isolates and fixed-LTR values (spec 002,
/// T091, US5 #4-#5, FR-045), and the catalogue's fees, durations, intakes
/// and mixed-script names (spec 005, T068, R16).
///
/// Each check reads the `Text` a component really renders, not the helper
/// it is built from. Every check asserts that the text exists, so none can
/// pass vacuously.
library;

import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/fee_card.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_row.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/catalogue/catalogue_samples.dart';
import '../helpers/component_harness.dart';

const _ar = Locale('ar');

/// U+2066 and U+2069, built from code points so the source holds no
/// invisible bidi characters (the analyzer rightly warns about literals).
final String _lri = String.fromCharCode(0x2066);
final String _pdi = String.fromCharCode(0x2069);

/// The text between the LRI and PDI of [text], or null when [text] has no
/// such pair.
String? _ltrInner(String text) {
  final match = RegExp('$_lri(.*)$_pdi').firstMatch(text);
  return match?.group(1);
}

/// Fails unless the one `Text` [finder] matches contains [input], wrapped
/// by `ltr` (U+2066 … U+2069) with the inner text equal to [input].
void _expectLtrWrapped(WidgetTester tester, Finder finder, String input) {
  expect(finder, findsOneWidget, reason: 'no text for "$input"');
  final data = tester.widget<Text>(finder).data ?? '';
  expect(data, contains(ltr(input)), reason: 'not LRI-wrapped');
  expect(_ltrInner(data), input, reason: 'wrapped text differs from input');
}

void main() {
  group('bidi isolation of names', () {
    testWidgets('ar: a row titled "جامعة APU" renders FSI … PDI text and '
        'keeps its subtitle below and start-aligned', (tester) async {
      const title = 'جامعة APU';
      await forEachLayout(
        tester,
        (_) => const AppListRow(
          title: title,
          subtitle: 'London',
          leading: AppRowLeading.none,
          trailing: AppRowTrailing.none,
        ),
        (layout) {
          final titleFinder = find.text(isolate(title));
          final subtitleFinder = find.text('London');
          expect(titleFinder, findsOneWidget, reason: 'title is not isolated');
          expect(subtitleFinder, findsOneWidget);
          final titleRect = tester.getRect(titleFinder);
          final subRect = tester.getRect(subtitleFinder);
          expect(subRect.top, greaterThanOrEqualTo(titleRect.bottom));
          // Start is the right edge in Arabic, the left edge in English.
          if (layout.locale == _ar) {
            expect(subRect.right, moreOrLessEquals(titleRect.right));
          } else {
            expect(subRect.left, moreOrLessEquals(titleRect.left));
          }
        },
        layouts: [
          for (final l in ComponentLayout.all)
            if (l.locale == _ar || l.size == ComponentLayout.designSize) l,
        ],
      );
    });

    testWidgets('a subtitle name is isolated too', (tester) async {
      await pumpComponent(
        tester,
        (_) => const AppListRow(
          title: 'Course',
          subtitleName: 'جامعة APU',
          subtitle: 'London',
          leading: AppRowLeading.none,
          trailing: AppRowTrailing.none,
        ),
        locale: _ar,
      );
      expect(
        find.text('${isolate('جامعة APU')}\u00A0· London'),
        findsOneWidget,
      );
    });
  });

  group('fixed-LTR values are LRI-wrapped and equal the input', () {
    testWidgets('list row price', (tester) async {
      await forEachLayout(
        tester,
        (_) => const AppListRow(
          title: 'APU',
          leading: AppRowLeading.none,
          trailing: AppRowTrailing.price(r'$7,000 / yr'),
        ),
        (layout) => _expectLtrWrapped(
          tester,
          find.text(ltr(r'$7,000 / yr')),
          r'$7,000 / yr',
        ),
      );
    });

    testWidgets('phone field code', (tester) async {
      await forEachLayout(
        tester,
        (_) => const AppPhoneField(label: 'Phone', countryCode: '+20'),
        (layout) => _expectLtrWrapped(tester, find.text(ltr('+20')), '+20'),
      );
    });

    testWidgets('compact university card fee line', (tester) async {
      await forEachLayout(
        tester,
        (_) => const AppUniversityCard.compact(name: 'APU', fee: r'$7,000'),
        (layout) => _expectLtrWrapped(
          tester,
          find.textContaining(_lri),
          r'$7,000',
        ),
      );
    });

    testWidgets('full university card stat values', (tester) async {
      await forEachLayout(
        tester,
        (_) => const AppUniversityCard.full(
          name: 'APU',
          country: 'UK',
          stats: [
            (label: 'a', value: '1,200'),
            (label: 'b', value: '+44 20'),
            (label: 'c', value: '3'),
          ],
        ),
        (layout) {
          for (final value in ['1,200', '+44 20', '3']) {
            _expectLtrWrapped(tester, find.text(ltr(value)), value);
          }
        },
      );
    });
  });

  group('catalogue (spec 005, T068)', () {
    // Values as the catalogue sends them: Latin text and Western digits,
    // which an Arabic paragraph would otherwise reorder.
    const fee = 'MYR 25,000';
    const durationText = '3 - 4 Years';
    const intakes = 'January, May, September';
    const studyMode = 'Full Time';
    const scholarshipText = r'10% discount, $4170 after discount per year.';
    // A programme name mixing scripts, as some catalogue names do.
    const mixedName = 'Diploma in محاسبة (Accounting)';

    Programme programme({
      ProgrammeDuration? duration = const DurationText(durationText),
    }) {
      final sample = CatalogueSamples.programme();
      return Programme(
        id: sample.id,
        name: mixedName,
        university: sample.university,
        level: sample.level,
        departmentId: sample.departmentId,
        departmentName: sample.departmentName,
        duration: duration,
        studyMode: studyMode,
        intakes: intakes,
        fee: fee,
        scholarship: const Scholarship(text: scholarshipText),
      );
    }

    testWidgets('fee card: the fee LRI-wrapped, the scholarship line '
        'isolated', (tester) async {
      await forEachLayout(
        tester,
        (_) => FeeCard(programme: programme()),
        (layout) {
          _expectLtrWrapped(tester, find.text(ltr(fee)), fee);
          expect(find.text(isolate(scholarshipText)), findsOneWidget);
        },
      );
    });

    testWidgets('P.1 tiles: duration text, study mode and intakes '
        'LRI-wrapped', (tester) async {
      await forEachLayout(
        tester,
        (_) => ProgrammeTiles(programme: programme()),
        (layout) {
          for (final value in [durationText, studyMode, intakes]) {
            _expectLtrWrapped(tester, find.text(ltr(value)), value);
          }
        },
      );
    });

    testWidgets('ar: a duration in years reads in Arabic with Western '
        'digits, its decimal kept', (tester) async {
      await pumpComponent(
        tester,
        (_) => ProgrammeTiles(
          programme: programme(duration: const DurationYears(1.5)),
        ),
        locale: _ar,
      );
      expect(find.text('1.5 سنة'), findsOneWidget);
    });

    testWidgets('U.2 row: a mixed-script name isolated; "{duration} · '
        '{intakes}" one LTR run; the fee LRI-wrapped', (tester) async {
      await forEachLayout(
        tester,
        (context) => ProgrammeRow.of(context, programme(), onTap: () {}),
        (layout) {
          expect(find.text(isolate(mixedName)), findsOneWidget);
          _expectLtrWrapped(
            tester,
            find.text(ltr('${ltr(durationText)} · ${ltr(intakes)}')),
            '${ltr(durationText)} · ${ltr(intakes)}',
          );
          _expectLtrWrapped(tester, find.text(ltr(fee)), fee);
        },
      );
    });

    testWidgets('ar: U.7 and P.2 row: the duration and the fee each '
        'LRI-wrapped, "/ سنة" after them right to left', (tester) async {
      await pumpComponent(
        tester,
        (context) => ProgrammeRow.withFee(context, programme(), onTap: () {}),
        locale: _ar,
      );
      expect(find.text(isolate(mixedName)), findsOneWidget);
      expect(
        find.text('${ltr(durationText)} · ${ltr(fee)} / سنة'),
        findsOneWidget,
      );
    });
  });
}
