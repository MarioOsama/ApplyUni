import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/universities_carousel.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../catalogue_samples.dart';

void main() {
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();

  final universities = [
    CatalogueSamples.bareUniversity(
      name: CatalogueSamples.longestUniversityName,
    ),
    University(
      id: 1,
      name: 'جامعة APU',
      feeFrom: '7000',
      logoUrl: Uri.parse('https://abeereducation.com/storage/apu.png'),
      photoUrl: Uri.parse('https://abeereducation.com/storage/apu.jpg'),
    ),
    for (var id = 100; id < 115; id++)
      CatalogueSamples.university(id: id, name: 'University $id'),
  ];

  Widget carousel({
    List<University>? list,
    VoidCallback? onSeeAll,
    ValueChanged<int>? onUniversity,
  }) => UniversitiesCarousel(
    universities: list ?? universities,
    onSeeAll: onSeeAll ?? () {},
    onUniversity: onUniversity ?? (_) {},
  );

  testWidgets('the heading, "See all {count}" and compact cards, EN and AR at '
      '1.3 with the longest name', (tester) async {
    await forEachLayout(tester, (_) => carousel(), (layout) {
      expectNoOverflow(tester);
      final s = layout.locale.languageCode == 'ar' ? ar : en;
      expect(find.text(s.universitiesTitle), findsOneWidget);
      expect(find.text(s.exploreSeeAll(universities.length)), findsOneWidget);
      // Western digits in both languages (FR-037).
      expect(s.exploreSeeAll(universities.length), contains('17'));
      final cards = tester.widgetList<AppUniversityCard>(
        find.byType(AppUniversityCard),
      );
      expect(cards.first.name, CatalogueSamples.longestUniversityName);
    }, gutter: false);
  });

  testWidgets('shows the first ten, in catalogue order', (tester) async {
    await pumpComponent(tester, (_) => carousel(), gutter: false);
    final keys = tester
        .widgetList<AppUniversityCard>(
          find.byType(AppUniversityCard, skipOffstage: false),
        )
        .map((card) => card.key)
        .toList();
    expect(keys, hasLength(UniversitiesCarousel.maxCards));
    expect(keys.first, const ValueKey('carousel-35'));
    expect(keys[1], const ValueKey('carousel-1'));
    expect(keys.last, const ValueKey('carousel-107'));
  });

  testWidgets('missing data: no fee line, placeholders for photo and logo', (
    tester,
  ) async {
    await pumpComponent(tester, (_) => carousel(), gutter: false);
    final bare = tester.widget<AppUniversityCard>(
      find.byKey(const ValueKey('carousel-35')),
    );
    expect(bare.fee, isNull);
    expect(bare.photo, isNull);
    expect(bare.logo, isNull);
    final within = find.descendant(
      of: find.byKey(const ValueKey('carousel-35')),
      matching: find.byType(Text),
    );
    expect(tester.widgetList(within), hasLength(1));
    // A null image is the component's placeholder, never an empty frame.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('carousel-35')),
        matching: find.byType(AppImage),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('a card with data carries its fee and image addresses', (
    tester,
  ) async {
    await pumpComponent(tester, (_) => carousel(), gutter: false);
    final apu = tester.widget<AppUniversityCard>(
      find.byKey(const ValueKey('carousel-1')),
    );
    expect(apu.fee, '7000');
    expect(
      apu.photo,
      const NetworkImage('https://abeereducation.com/storage/apu.jpg'),
    );
    expect(
      apu.logo,
      const NetworkImage('https://abeereducation.com/storage/apu.png'),
    );
    Finder inApu(Finder finder) => find.descendant(
      of: find.byKey(const ValueKey('carousel-1')),
      matching: finder,
    );
    expect(inApu(find.text(en.universityFeeLine(ltr('7000')))), findsOneWidget);
    expect(inApu(find.text(isolate('جامعة APU'))), findsOneWidget);
  });

  testWidgets('taps carry the id; "See all" opens the list', (tester) async {
    int? opened;
    var seeAll = 0;
    await pumpComponent(
      tester,
      (_) => carousel(
        onSeeAll: () => seeAll++,
        onUniversity: (id) => opened = id,
      ),
      gutter: false,
    );
    await tester.tap(find.byKey(const ValueKey('carousel-35')));
    await tester.tap(find.text(en.exploreSeeAll(universities.length)));
    expect(opened, 35);
    expect(seeAll, 1);
    expectMinTapTarget(tester, find.byType(AppTextLink));
  });

  testWidgets('Arabic: the row starts at the right edge', (tester) async {
    for (final locale in ComponentLayout.locales) {
      await pumpComponent(
        tester,
        (_) => carousel(),
        locale: locale,
        gutter: false,
      );
      final first = tester.getRect(find.byKey(const ValueKey('carousel-35')));
      final second = tester.getRect(find.byKey(const ValueKey('carousel-1')));
      if (locale.languageCode == 'ar') {
        expect(first.left, greaterThan(second.left));
      } else {
        expect(first.left, lessThan(second.left));
      }
    }
  });

  testWidgets('the heading is a header for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(tester, (_) => carousel(), gutter: false);
    expect(
      tester.getSemantics(find.text(en.universitiesTitle)),
      containsSemantics(isHeader: true),
    );
    handle.dispose();
  });
}
