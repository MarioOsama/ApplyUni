import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/fee_card.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_details_content.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_tiles.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/comparison_table.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../catalogue/catalogue_samples.dart';

// Compare keeps its own copy of P.1's formatting (it can't import
// catalogue's presentation). These tests compare what the table holds with
// what P.1's own widgets print, so the two can't drift apart.

const List<Level> _levels = [
  CatalogueSamples.diploma,
  CatalogueSamples.bachelor,
];

Programme _programme({
  int levelId = 6,
  String levelName = 'Diploma',
  ProgrammeDuration? duration,
  Scholarship? scholarship,
  String? fee = r'5800$',
  String? studyMode = 'Full-time',
  String? intakes = 'Mar, Jul, Sep, Nov',
}) => Programme(
  id: 1,
  name: 'Diploma in Accounting',
  university: const UniversityRef(id: 1, name: 'جامعة APU'),
  level: LevelRef(id: levelId, name: levelName),
  departmentId: 1,
  departmentName: 'ACCOUNTING',
  fee: fee,
  duration: duration,
  studyMode: studyMode,
  intakes: intakes,
  scholarship: scholarship,
);

// The programmes cover each value shape: years (whole, decimal, 1), the
// catalogue's duration text, a scholarship text and a percentage.
final _cases = <Programme>[
  _programme(duration: const DurationYears(2)),
  _programme(duration: const DurationYears(1)),
  _programme(
    duration: const DurationYears(2.5),
    scholarship: const Scholarship(percentage: 30),
  ),
  _programme(
    duration: const DurationText('Full time: 1 year | Part time: 2 years'),
    scholarship: const Scholarship(percentage: 12.5),
    levelId: 5,
    levelName: 'Bachelor',
  ),
  _programme(
    duration: const DurationYears(3),
    scholarship: const Scholarship(
      text: r'10% discount, $4170 after discount per year.',
    ),
    studyMode: 'Part-time',
    intakes: 'Sep',
  ),
];

// Every string P.1's fee card and tiles draw for [programme].
Future<List<String>> _p1Strings(
  WidgetTester tester,
  Programme programme,
  Locale locale,
) async {
  await pumpComponent(
    tester,
    (_) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FeeCard(programme: programme),
        ProgrammeTiles(programme: programme),
      ],
    ),
    locale: locale,
    size: const Size(402, 1600),
  );
  return [
    for (final text in tester.widgetList<Text>(find.byType(Text)))
      if (text.data != null) text.data!,
  ];
}

void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    final l10n = locale.languageCode == 'ar'
        ? AppLocalizationsAr()
        : AppLocalizationsEn();

    testWidgets('${locale.languageCode}: fee, scholarship, duration, study '
        'mode and intakes read as P.1 prints them', (tester) async {
      for (final programme in _cases) {
        final table = ComparisonTable(
          programmes: [programme],
          l10n: l10n,
          locale: locale,
          levels: _levels,
        );
        String? value(ComparisonRowKind kind) => table.rows
            .where((row) => row.kind == kind)
            .firstOrNull
            ?.values
            .single;
        final p1 = await _p1Strings(tester, programme, locale);

        expect(p1, contains(value(ComparisonRowKind.fee)));
        expect(p1, contains(value(ComparisonRowKind.studyMode)));
        expect(p1, contains(value(ComparisonRowKind.intakes)));
        expect(p1, contains(value(ComparisonRowKind.duration)));
        final scholarship = value(ComparisonRowKind.scholarship);
        if (programme.scholarship == null) {
          expect(scholarship, isNull);
        } else {
          expect(p1, contains(scholarship));
        }
      }
    });

    testWidgets(
      '${locale.languageCode}: level reads as the level tag on P.1, with and '
      'without the levels list',
      (tester) async {
        for (final levels in [_levels, <Level>[]]) {
          for (final programme in _cases) {
            await pumpComponent(
              tester,
              (_) => ProgrammeDetailsContent(
                programme: programme,
                university: null,
                levels: levels,
                fields: const [],
                onUniversity: () {},
                onSeeEvery: () {},
              ),
              locale: locale,
              size: const Size(402, 2400),
            );
            final p1 = [
              for (final text in tester.widgetList<Text>(find.byType(Text)))
                if (text.data != null) text.data!,
            ];
            final table = ComparisonTable(
              programmes: [programme],
              l10n: l10n,
              locale: locale,
              levels: levels,
            );
            final level = table.rows
                .singleWhere((row) => row.kind == ComparisonRowKind.level)
                .values
                .single;
            expect(p1, contains(level));
          }
        }
      },
    );

    test('${locale.languageCode}: level reads as the catalogue names it', () {
      for (final programme in _cases) {
        final level = _levels.singleWhere(
          (level) => level.id == programme.level.id,
        );
        final table = ComparisonTable(
          programmes: [programme],
          l10n: l10n,
          locale: locale,
          levels: _levels,
        );
        expect(
          table.rows
              .singleWhere((row) => row.kind == ComparisonRowKind.level)
              .values
              .single,
          CatalogueText.levelName(level, locale),
        );
      }
    });

    test('${locale.languageCode}: duration matches CatalogueText', () {
      for (final programme in _cases) {
        final table = ComparisonTable(
          programmes: [programme],
          l10n: l10n,
          locale: locale,
        );
        expect(
          table.rows
              .singleWhere((row) => row.kind == ComparisonRowKind.duration)
              .values
              .single,
          CatalogueText.durationText(l10n, programme.duration!),
        );
      }
    });
  }
}
