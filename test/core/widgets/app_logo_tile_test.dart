// AppLogoTile and AppAppBar.back's logo and subtitle (spec 005: U.7's
// header and P.2's bar; Maro 2026-11-08).
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/app_app_bar.dart';
import 'package:apply_uni_app/core/widgets/app_logo_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import 'app_app_bar_helpers.dart';

void main() {
  testWidgets(
    'the header tile is 56, the compact 48, the column 40 and the bar 36, on '
    'the placeholder when the image is null',
    (tester) async {
      await forEachLayout(
        tester,
        (_) => const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogoTile.header(key: Key('header'), image: null),
            AppLogoTile.compact(key: Key('compact'), image: null),
            AppLogoTile.column(key: Key('column'), image: null),
            AppLogoTile.bar(key: Key('bar'), image: null),
          ],
        ),
        (_) {
          expect(
            tester.getSize(find.byKey(const Key('header'))),
            Size.square(AppSizes.logoHeader),
          );
          expect(
            tester.getSize(find.byKey(const Key('compact'))),
            Size.square(AppSizes.logoProgramme),
          );
          expect(
            tester.getSize(find.byKey(const Key('column'))),
            Size.square(AppSizes.logoRow),
          );
          expect(
            tester.getSize(find.byKey(const Key('bar'))),
            Size.square(AppSizes.logoBar),
          );
        },
      );
    },
  );

  testWidgets('the logo is decorative: nothing for a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => const AppLogoTile.header(image: null),
    );
    expect(
      tester.getSemantics(find.byType(AppLogoTile)).label,
      isEmpty,
    );
    semantics.dispose();
  });

  group('AppAppBar.back with a logo and subtitle (P.2)', () {
    Widget bar({String? subtitle, bool logo = true}) => AppAppBar.back(
      key: appBarKey,
      title: 'Programmes',
      subtitle: subtitle,
      logo: logo ? const AppLogoTile.bar(image: null) : null,
      onBack: () {},
    );

    testWidgets('back, the logo 10 after it, then the title over the '
        'subtitle, from the start edge in both languages', (tester) async {
      await forEachLayout(
        tester,
        (_) => bar(subtitle: 'جامعة APU · 30 programmes'),
        (layout) {
          expectNoOverflow(tester);
          final rtl = layout.locale.languageCode == 'ar';
          final back = tester.getRect(
            inBar(
              find.bySemanticsLabel(
                l10nOf(tester).actionBack,
              ),
            ),
          );
          final logo = tester.getRect(inBar(find.byType(AppLogoTile)));
          final title = tester.getRect(inBar(find.text('Programmes')));
          final subtitle = tester.getRect(
            inBar(find.text('جامعة APU · 30 programmes')),
          );
          if (rtl) {
            expect(logo.right, lessThan(back.left));
            expect(back.left - logo.right, moreOrLessEquals(AppSpacing.s10));
            expect(title.right, lessThan(logo.left));
          } else {
            expect(logo.left, greaterThan(back.right));
            expect(logo.left - back.right, moreOrLessEquals(AppSpacing.s10));
            expect(title.left, greaterThan(logo.right));
          }
          expect(subtitle.top, greaterThanOrEqualTo(title.bottom - 1));
        },
      );
    });

    testWidgets('without them the bar is as before: no logo, no subtitle', (
      tester,
    ) async {
      await pumpComponent(tester, (_) => bar(logo: false));
      expect(inBar(find.byType(AppLogoTile)), findsNothing);
      expect(inBar(find.byType(Column)), findsNothing);
    });

    testWidgets('only the title is a heading; back keeps its 48 target', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(tester, (_) => bar(subtitle: 'APU · 30 programmes'));
      expect(
        tester.getSemantics(inBar(find.text('Programmes'))),
        matchesSemantics(label: 'Programmes', isHeader: true),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });
  });
}
