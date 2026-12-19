import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bell_button.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/explore_header.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

void main() {
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();

  AppLocalizations l10n(ComponentLayout layout) =>
      layout.locale.languageCode == 'ar' ? ar : en;

  testWidgets('U.1: logo, "EN · ع", the bell with no dot, the title and the '
      'search slot', (tester) async {
    await forEachLayout(
      tester,
      (_) => ExploreHeader(
        onLanguage: () {},
        onBell: () {},
        search: const SizedBox(key: Key('search'), height: 52),
      ),
      (layout) {
        expectNoOverflow(tester);
        final s = l10n(layout);
        final bar = tester.widget<AppAppBar>(find.byType(AppAppBar));
        expect(bar.title, s.exploreTitle);
        expect(bar.subtitle, s.exploreSubtitle);
        expect(bar.languageLabel, 'EN · ع');
        // Never the dot: a count is the badge (spec 008 N.5).
        expect(bar.hasUnread, isFalse);
        expect(bar.unreadCount, isNull);
        expect(find.byKey(const Key('search')), findsOneWidget);
        expect(find.text(s.exploreTitle), findsOneWidget);
        expect(find.text(s.exploreSubtitle), findsOneWidget);
      },
      gutter: false,
    );
  });

  testWidgets('labels: the logo, the toggle and the bell, in both languages', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await forEachLayout(
      tester,
      (_) => ExploreHeader(onLanguage: () {}, onBell: () {}),
      (
        layout,
      ) {
        final s = l10n(layout);
        expect(find.bySemanticsLabel(s.appTitle), findsOneWidget);
        expect(find.bySemanticsLabel(s.switchLanguageLabel), findsOneWidget);
        expect(find.bySemanticsLabel(s.notificationsLabel), findsOneWidget);
        expect(find.bySemanticsLabel(s.notificationsUnreadLabel), findsNothing);
      },
      gutter: false,
    );
    handle.dispose();
  });

  testWidgets('the toggle and the bell take 48 x 48 and call back', (
    tester,
  ) async {
    var language = 0;
    var bellTaps = 0;
    await pumpComponent(
      tester,
      (_) => ExploreHeader(
        onLanguage: () => language++,
        onBell: () => bellTaps++,
      ),
      gutter: false,
    );
    expectMinTapTarget(tester, find.bySemanticsLabel(en.switchLanguageLabel));
    expectMinTapTarget(tester, find.bySemanticsLabel(en.notificationsLabel));
    await tester.tap(find.text('EN · ع'));
    await tester.tap(find.byIcon(AppIcons.bell));
    expect((language, bellTaps), (1, 1));
  });

  testWidgets(
    'mirrored in Arabic: the logo at the start, the bell at the end',
    (
      tester,
    ) async {
      for (final locale in ComponentLayout.locales) {
        await pumpComponent(
          tester,
          (_) => const ExploreHeader(),
          locale: locale,
          gutter: false,
        );
        final logo = tester.getCenter(
          find.bySemanticsLabel(
            locale.languageCode == 'ar' ? ar.appTitle : en.appTitle,
          ),
        );
        final bellAt = tester.getCenter(find.byIcon(AppIcons.bell));
        final rtl = locale.languageCode == 'ar';
        expect(rtl ? logo.dx > bellAt.dx : logo.dx < bellAt.dx, isTrue);
      }
    },
  );

  testWidgets('without callbacks the toggle and the bell are disabled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(tester, (_) => const ExploreHeader(), gutter: false);
    for (final label in [en.notificationsLabel, en.switchLanguageLabel]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        containsSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
        reason: label,
      );
    }
    handle.dispose();
  });

  testWidgets('N.5: the bell shows the count, "9+" above 9, and its label '
      'keeps the real count', (tester) async {
    final handle = tester.ensureSemantics();
    for (final (count, shown) in [(1, '1'), (3, '3'), (9, '9'), (12, '9+')]) {
      await forEachLayout(
        tester,
        (_) => ExploreHeader(unreadCount: count, onBell: () {}),
        (layout) {
          expectNoOverflow(tester);
          final s = l10n(layout);
          final bar = tester.widget<AppAppBar>(find.byType(AppAppBar));
          expect(bar.unreadCount, count);
          expect(bar.maxCount, ExploreHeader.maxBadgeCount);
          expect(bar.hasUnread, isFalse);
          expect(
            find.descendant(
              of: find.byType(NavBellButton),
              matching: find.text(shown),
            ),
            findsOneWidget,
            reason: '$count',
          );
          expect(
            find.bySemanticsLabel(s.notificationsUnreadCount(count)),
            findsOneWidget,
          );
          expect(find.bySemanticsLabel(s.notificationsLabel), findsNothing);
        },
        gutter: false,
      );
    }
    handle.dispose();
  });

  testWidgets('no count or zero: no badge, the plain bell', (tester) async {
    for (final count in [null, 0]) {
      await forEachLayout(
        tester,
        (_) => ExploreHeader(unreadCount: count, onBell: () {}),
        (layout) {
          expect(
            find.descendant(
              of: find.byType(NavBellButton),
              matching: find.byType(Text),
            ),
            findsNothing,
            reason: '$count',
          );
        },
        gutter: false,
      );
    }
  });
}
