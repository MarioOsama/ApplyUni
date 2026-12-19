import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/every_programme_link.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_header.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../catalogue_samples.dart';

void main() {
  group('UniversityHeader', () {
    testWidgets('the logo, the isolated name as a heading, the location', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(
        tester,
        (_) => UniversityHeader(university: CatalogueSamples.university()),
      );
      expect(find.byType(AppLogoTile), findsOneWidget);
      expect(
        tester.getSemantics(find.text(isolate('جامعة APU'))),
        matchesSemantics(label: isolate('جامعة APU'), isHeader: true),
      );
      expect(find.text(isolate('Kuala Lumpur')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('no location: the country; neither: no second line', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => const UniversityHeader(
          university: University(id: 1, name: 'APU', country: 'Malaysia'),
        ),
      );
      expect(find.text(isolate('Malaysia')), findsOneWidget);

      await pumpComponent(
        tester,
        (_) => UniversityHeader(university: CatalogueSamples.bareUniversity()),
      );
      expect(find.byType(Text), findsOneWidget);
    });

    testWidgets('the longest name at 1.3 in en and ar: no overflow', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (_) => UniversityHeader(
          university: CatalogueSamples.university(
            name: CatalogueSamples.longestUniversityName,
          ),
        ),
        (_) => expectNoOverflow(tester),
      );
    });
  });

  testWidgets('EveryProgrammeLink: the cap, the text and a chevron; it '
      'opens P.2', (tester) async {
    var taps = 0;
    await pumpComponent(tester, (_) => EveryProgrammeLink(onTap: () => taps++));
    final row = tester.widget<AppListRow>(find.byType(AppListRow));
    expect(row.title, AppLocalizationsEn().seeEveryProgramme);
    expect(row.trailing, AppRowTrailing.chevron);
    await tester.tap(find.byType(AppListRow));
    expect(taps, 1);
  });
}
