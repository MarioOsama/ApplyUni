import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_university_card.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../catalogue_samples.dart';

const _longProgramme = 'Computing, Technology & Games Development Programmes';
const _longIntakes = 'February,July, September, November';

Programme _programme(int id, {String? name, bool sparse = false}) => Programme(
  id: id,
  name: name ?? 'Diploma in Accounting $id',
  university: const UniversityRef(id: 1, name: 'جامعة APU'),
  level: const LevelRef(id: 6, name: 'Diploma'),
  departmentId: 1,
  departmentName: 'ACCOUNTING',
  duration: sparse ? null : const DurationText('2 Years.'),
  intakes: sparse ? null : 'March, July',
  fee: sparse ? null : '5800',
);

UniversityProgrammes _group(int programmes, {bool listed = true}) =>
    UniversityProgrammes(
      university: const UniversityRef(id: 1, name: 'Unlisted College'),
      listed: listed ? CatalogueSamples.university() : null,
      programmes: [for (var i = 1; i <= programmes; i++) _programme(i)],
    );

void main() {
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();

  Future<_Taps> pumpCard(
    WidgetTester tester,
    UniversityProgrammes group, {
    bool expanded = false,
    String? levelName = 'Diploma',
    Locale locale = const Locale('en'),
  }) async {
    final taps = _Taps();
    await pumpComponent(
      tester,
      (_) => SingleChildScrollView(
        child: FieldUniversityCard(
          group: group,
          expanded: expanded,
          levelName: levelName,
          onUniversity: () => taps.university++,
          onProgramme: taps.programmes.add,
          onExpand: () => taps.expand++,
        ),
      ),
      locale: locale,
    );
    return taps;
  }

  Finder row(String key) => find.byKey(ValueKey(key));

  testWidgets('a listed university: logo, name, where, chevron; it opens', (
    tester,
  ) async {
    final taps = await pumpCard(tester, _group(1));
    final header = tester.widget<AppListRow>(row('university-header'));
    expect(header.title, 'جامعة APU');
    expect(header.subtitleName, isNotNull);
    expect(header.trailing, AppRowTrailing.chevron);
    await tester.tap(row('university-header'));
    expect(taps.university, 1);
  });

  testWidgets('an unlisted university: its name only, no chevron, no tap', (
    tester,
  ) async {
    final taps = await pumpCard(tester, _group(1, listed: false));
    final header = tester.widget<AppListRow>(row('university-header'));
    expect(header.title, 'Unlisted College');
    expect(header.subtitleName, isNull);
    expect(header.subtitle, isNull);
    expect(header.trailing, AppRowTrailing.none);
    expect(header.onTap, isNull);
    await tester.tap(row('university-header'));
    expect(taps.university, 0);
  });

  testWidgets('one programme: one row, no "+ more"', (tester) async {
    await pumpCard(tester, _group(1));
    expect(row('programme-1'), findsOneWidget);
    expect(row('more'), findsNothing);
  });

  testWidgets('two programmes: both, no "+ more"', (tester) async {
    await pumpCard(tester, _group(2));
    expect(row('programme-2'), findsOneWidget);
    expect(row('more'), findsNothing);
  });

  testWidgets('seven programmes: the first two and "+ 5 more Diploma '
      'programmes", which expands', (tester) async {
    final taps = await pumpCard(tester, _group(7));
    expect(row('programme-1'), findsOneWidget);
    expect(row('programme-2'), findsOneWidget);
    expect(row('programme-3'), findsNothing);
    expect(
      tester.widget<AppListRow>(row('more')).title,
      en.fieldMoreAtLevel(5, isolate('Diploma')),
    );
    await tester.tap(row('more'));
    expect(taps.expand, 1);
  });

  testWidgets('with every level, "+ 5 more programmes"', (tester) async {
    await pumpCard(tester, _group(7), levelName: null);
    expect(tester.widget<AppListRow>(row('more')).title, en.fieldMoreAny(5));
  });

  testWidgets('expanded: every programme, no "+ more"', (tester) async {
    await pumpCard(tester, _group(7), expanded: true);
    for (var i = 1; i <= 7; i++) {
      expect(row('programme-$i'), findsOneWidget);
    }
    expect(row('more'), findsNothing);
  });

  testWidgets('a programme row: name, "{duration} · {intakes}" LTR, the fee; '
      'it opens the programme', (tester) async {
    final taps = await pumpCard(tester, _group(2));
    final programme = tester.widget<AppListRow>(row('programme-1'));
    expect(programme.title, 'Diploma in Accounting 1');
    expect(
      programme.subtitle,
      ltr('${ltr('2 Years.')} · ${ltr('March, July')}'),
    );
    expect(
      programme.trailing,
      isA<AppRowPriceTrailing>().having((t) => t.price, 'price', '5800'),
    );
    await tester.tap(row('programme-2'));
    expect(taps.programmes, [2]);
  });

  testWidgets('a duration or intakes alone: that part, no separator', (
    tester,
  ) async {
    Programme only(int id, {DurationText? duration, String? intakes}) =>
        Programme(
          id: id,
          name: 'Diploma in Accounting $id',
          university: const UniversityRef(id: 1, name: 'U'),
          level: const LevelRef(id: 6, name: 'Diploma'),
          departmentId: 1,
          departmentName: 'ACCOUNTING',
          duration: duration,
          intakes: intakes,
        );
    await pumpCard(
      tester,
      UniversityProgrammes(
        university: const UniversityRef(id: 1, name: 'U'),
        listed: CatalogueSamples.bareUniversity(),
        programmes: [
          only(1, duration: const DurationText('2 Years.')),
          only(2, intakes: 'March'),
        ],
      ),
    );
    expect(
      tester.widget<AppListRow>(row('programme-1')).subtitle,
      ltr(ltr('2 Years.')),
    );
    expect(
      tester.widget<AppListRow>(row('programme-2')).subtitle,
      ltr(ltr('March')),
    );
    expect(find.textContaining('·'), findsNothing);
  });

  testWidgets('a programme with nothing optional: its name only (FR-003)', (
    tester,
  ) async {
    await pumpCard(
      tester,
      UniversityProgrammes(
        university: const UniversityRef(id: 1, name: 'U'),
        listed: CatalogueSamples.bareUniversity(),
        programmes: [_programme(1, sparse: true)],
      ),
    );
    final programme = tester.widget<AppListRow>(row('programme-1'));
    expect(programme.subtitle, isNull);
    expect(programme.trailing, AppRowTrailing.none);
    final header = tester.widget<AppListRow>(row('university-header'));
    expect(header.subtitleName, isNull);
    expect(find.textContaining('null'), findsNothing);
  });

  testWidgets('the Arabic "+ more" with the Arabic level name', (tester) async {
    await pumpCard(
      tester,
      _group(7),
      levelName: CatalogueSamples.diploma.arabicName,
      locale: const Locale('ar'),
    );
    expect(
      tester.widget<AppListRow>(row('more')).title,
      ar.fieldMoreAtLevel(5, isolate('دبلومه')),
    );
  });

  testWidgets('long names at 1.3 in en and ar: no overflow', (tester) async {
    final group = UniversityProgrammes(
      university: const UniversityRef(id: 1, name: 'U'),
      listed: CatalogueSamples.university(
        name: CatalogueSamples.longestUniversityName,
      ),
      programmes: [
        const Programme(
          id: 1,
          name: _longProgramme,
          university: UniversityRef(id: 1, name: 'U'),
          level: LevelRef(id: 6, name: 'Diploma'),
          departmentId: 1,
          departmentName: 'X',
          duration: DurationYears(2.5),
          intakes: _longIntakes,
          fee: '12345678 MYR',
        ),
        _programme(2),
        _programme(3),
      ],
    );
    await forEachLayout(
      tester,
      (_) => SingleChildScrollView(
        child: FieldUniversityCard(
          group: group,
          expanded: false,
          levelName: 'Foundation',
          onUniversity: () {},
          onProgramme: (_) {},
          onExpand: () {},
        ),
      ),
      (_) {
        expectNoOverflow(tester);
        expectMinTapTarget(tester, row('more'));
      },
    );
  });
}

class _Taps {
  int university = 0;
  int expand = 0;
  final List<int> programmes = [];
}
