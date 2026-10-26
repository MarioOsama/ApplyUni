/// RTL and bidi audit, part 1: isolates and fixed-LTR values (spec 002,
/// T091, US5 #4-#5, FR-045).
///
/// Each check reads the `Text` a component really renders, not the helper
/// it is built from. Every check asserts that the text exists, so none can
/// pass vacuously.
library;

import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
      expect(find.text('${isolate('جامعة APU')} · London'), findsOneWidget);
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
}
