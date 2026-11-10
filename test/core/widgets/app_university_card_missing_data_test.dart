import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_university_card.dart';
import 'package:apply_uni_app/core/widgets/src/university_card_parts.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

// What the card leaves out when the catalogue doesn't send a value (spec
// 005 FR-003, US1 #3): no empty line, no empty cell, no "null".
void main() {
  final en = AppLocalizationsEn();

  Iterable<String> texts(WidgetTester tester) => tester
      .widgetList<Text>(
        find.descendant(
          of: find.byType(AppUniversityCard),
          matching: find.byType(Text),
        ),
      )
      .map((text) => text.data ?? '');

  void expectNoEmptyText(WidgetTester tester) {
    for (final text in texts(tester)) {
      expect(text.trim(), isNotEmpty);
      expect(text, isNot(contains('null')));
    }
  }

  testWidgets('compact with no fee shows the name alone', (tester) async {
    await forEachLayout(
      tester,
      (_) => const AppUniversityCard.compact(name: 'IMU UNIVERSITY'),
      (_) {
        expectNoOverflow(tester);
        expect(texts(tester), hasLength(1));
        expect(find.textContaining('/'), findsNothing);
        expectNoEmptyText(tester);
      },
    );
  });

  testWidgets('compact with a fee still shows its line', (tester) async {
    await pumpComponent(
      tester,
      (_) => const AppUniversityCard.compact(name: 'APU', fee: '7000'),
    );
    expect(texts(tester).last, en.universityFeeLine(ltr('7000')));
  });

  testWidgets('full with no country leaves its line out', (tester) async {
    await forEachLayout(
      tester,
      (_) => const AppUniversityCard.full(
        name: 'IMU UNIVERSITY',
        stats: [(label: 'Programmes', value: '40')],
      ),
      (_) {
        expectNoOverflow(tester);
        expectNoEmptyText(tester);
        // The name, then the one cell's label and value.
        expect(texts(tester), hasLength(3));
      },
    );
  });

  testWidgets('full keeps three columns when stats are left out', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (_) => const AppUniversityCard.full(
        name: 'IMU UNIVERSITY',
        country: 'Malaysia',
        stats: [(label: 'Programmes', value: '40')],
      ),
    );
    final cell = tester.getSize(find.byType(UniversityStatCell));
    final card = tester.getSize(find.byType(AppUniversityCard));
    expect(find.byType(UniversityStatCell), findsOneWidget);
    // A third of the content row, not the whole of it.
    expect(cell.width, lessThan(card.width / 2));
    expectNoEmptyText(tester);
  });

  testWidgets('full with no stats leaves the row out', (tester) async {
    await pumpComponent(
      tester,
      (_) => const AppUniversityCard.full(
        name: 'IMU UNIVERSITY',
        country: 'Malaysia',
        stats: [],
      ),
    );
    expect(find.byType(UniversityStatCell), findsNothing);
    expect(find.byType(IntrinsicHeight), findsNothing);
    expect(texts(tester), [isolate('IMU UNIVERSITY'), 'Malaysia']);
  });
}
