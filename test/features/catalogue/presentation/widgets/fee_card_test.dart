import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/fee_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

// Programme 264 as `programs/264` sends it (program_by_id_scholarship_200).
const _text = r'10% discount, $2,350 after discount per year.';

Programme _programme({String? fee = '2600', Scholarship? scholarship}) =>
    Programme(
      id: 264,
      name: 'Diploma in Digital Business',
      university: const UniversityRef(id: 7, name: 'جامعة MMU'),
      level: const LevelRef(id: 6, name: 'Diploma'),
      departmentId: 5,
      departmentName: 'BUSINESS, MANAGEMENT, MARKETING',
      fee: fee,
      scholarship: scholarship,
    );

void main() {
  testWidgets('fee only: the label, the figure LTR and the note', (
    tester,
  ) async {
    await pumpComponent(tester, (_) => FeeCard(programme: _programme()));
    expect(find.text('Tuition per year'), findsOneWidget);
    expect(find.text(ltr('2600')), findsOneWidget);
    expect(
      find.text(
        'As published by the university. Your counsellor confirms the '
        'currency and full breakdown.',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(AppIcons.badgePercent), findsNothing);
  });

  testWidgets("fee and text (programme 264's): the figure stays, the text "
      'follows it as sent', (tester) async {
    await pumpComponent(
      tester,
      (_) => FeeCard(
        programme: _programme(scholarship: const Scholarship(text: _text)),
      ),
    );
    expect(find.text(ltr('2600')), findsOneWidget);
    expect(find.text(isolate(_text)), findsOneWidget);
    expect(find.byIcon(AppIcons.badgePercent), findsOneWidget);
    // Under the figure, above the note.
    final figure = tester.getRect(find.text(ltr('2600')));
    final line = tester.getRect(find.text(isolate(_text)));
    final note = tester.getRect(find.textContaining('As published'));
    expect(line.top, greaterThanOrEqualTo(figure.bottom));
    expect(note.top, greaterThanOrEqualTo(line.bottom));
  });

  testWidgets('fee and a percentage only: "{n}% scholarship"', (tester) async {
    await pumpComponent(
      tester,
      (_) => FeeCard(
        programme: _programme(scholarship: const Scholarship(percentage: 30)),
      ),
    );
    expect(find.text('30% scholarship'), findsOneWidget);
  });

  testWidgets('Arabic: the label in Arabic, the fee still LTR', (tester) async {
    await pumpComponent(
      tester,
      (_) => FeeCard(
        programme: _programme(scholarship: const Scholarship(percentage: 12.5)),
      ),
      locale: const Locale('ar'),
    );
    expect(find.text(ltr('2600')), findsOneWidget);
    expect(find.textContaining('12.5'), findsOneWidget);
    expect(find.text('Tuition per year'), findsNothing);
  });

  testWidgets('no fee: the card is left out', (tester) async {
    final programme = _programme(fee: null);
    expect(FeeCard.shows(programme), isFalse);
    expect(FeeCard.shows(_programme()), isTrue);
    await pumpComponent(tester, (_) => FeeCard(programme: programme));
    expect(find.byType(AppStatTile), findsNothing);
  });

  testWidgets('a long scholarship text at 1.3 in en and ar: no overflow', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (_) => FeeCard(
        programme: _programme(
          fee: 'USD14,829',
          scholarship: const Scholarship(text: '$_text $_text $_text'),
        ),
      ),
      (_) => expectNoOverflow(tester),
    );
  });
}
