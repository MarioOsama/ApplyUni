import 'package:apply_uni_app/app/dev/dev_flow_page.dart';
import 'package:apply_uni_app/app/dev/dev_language_switch.dart';
import 'package:apply_uni_app/app/dev/dev_tab_sub_page.dart';
import 'package:apply_uni_app/app/dev/dev_tools_page.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_page.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/component_harness.dart';
import 'dev_app_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The list row titled [title]. Matched on the widget, not its text: the
/// row bidi-isolates its title, so the rendered text has extra characters.
Finder _row(String title) => find.byWidgetPredicate(
  (widget) => widget is AppListRow && widget.title == title,
  description: 'AppListRow "$title"',
);

/// The Dev tools row that opens [tab]'s sub-screen.
Finder _tabLink(AppTab tab, [AppLocalizations? l10n]) =>
    _row('${tab.label(l10n ?? _en)} test sub-screen');

final Finder _flowLink = _row('Flow test');
final Finder _galleryLink = _row('Component gallery');

/// Opens Dev tools directly, as `flutter run --route /dev` would.
Future<void> _openDevTools(WidgetTester tester, GoRouter router) async {
  router.goNamed(AppRoutes.devTools);
  await tester.pumpAndSettle();
  expect(find.byType(DevToolsPage), findsOneWidget);
}

/// Scrolls [link] into view and taps it.
Future<void> _tap(WidgetTester tester, Finder link) async {
  await tester.ensureVisible(link);
  await tester.pumpAndSettle();
  await tester.tap(link);
  await tester.pumpAndSettle();
}

void main() {
  final harness = DevAppHarness();

  setUp(harness.setUp);
  tearDown(harness.tearDown);

  group('DevToolsPage', () {
    for (final language in AppLanguage.values) {
      final l10n = lookupAppLocalizations(language.locale);
      for (final size in const [
        ComponentLayout.smallSize,
        ComponentLayout.largeSize,
      ]) {
        testWidgets('builds with no overflow in ${language.name}, '
            '${size.width.toStringAsFixed(0)}x'
            '${size.height.toStringAsFixed(0)} @1.3', (tester) async {
          final router = await harness.pump(
            tester,
            language: language,
            size: size,
            textScale: ComponentLayout.largeTextScale,
          );
          await _openDevTools(tester, router);

          expectNoOverflow(tester);
          expect(
            find.descendant(
              of: find.byType(AppAppBar),
              matching: find.text(l10n.devToolsLabel),
            ),
            findsOneWidget,
          );
          expect(find.byType(DevLanguageSwitch), findsOneWidget);
          for (final tab in AppTab.values) {
            expect(_tabLink(tab, l10n), findsOneWidget);
          }
          expect(_flowLink, findsOneWidget);
          expect(_galleryLink, findsOneWidget);
          // On the root navigator: the page covers the tab bar.
          expect(find.byType(AppTabBar), findsNothing);
        });
      }
    }

    testWidgets('the language switch changes the whole app language', (
      tester,
    ) async {
      final router = await harness.pump(tester);
      await _openDevTools(tester, router);
      TextDirection direction() =>
          Directionality.of(tester.element(find.byType(DevToolsPage)));
      expect(direction(), TextDirection.ltr);

      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();

      // The app-wide cubit changed, so the app rebuilt in Arabic, right to
      // left, with the page still open.
      expect(harness.localeCubit.state.language, AppLanguage.ar);
      verify(() => harness.setLanguage(AppLanguage.ar)).called(1);
      expect(direction(), TextDirection.rtl);
      expect(
        find.text(lookupAppLocalizations(const Locale('ar')).devToolsLabel),
        findsOneWidget,
      );
      expect(locationOf(router), AppRoutes.devToolsPath);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(harness.localeCubit.state.language, AppLanguage.en);
      expect(direction(), TextDirection.ltr);
    });

    for (final tab in AppTab.values) {
      testWidgets('the ${tab.name} link opens its sub-screen inside the '
          'branch, and back returns to the tab root', (tester) async {
        final router = await harness.pump(tester);
        await _openDevTools(tester, router);

        await _tap(tester, _tabLink(tab));

        expect(locationOf(router), '${tab.path}/${AppRoutes.devTabSubPath}');
        expect(
          tester.widget<DevTabSubPage>(find.byType(DevTabSubPage)).tab,
          tab,
        );
        expect(selectedTab(tester), tab);

        await tester.tap(find.byIcon(AppIcons.chevronLeft));
        await tester.pumpAndSettle();

        expect(locationOf(router), tab.path);
        if (tab == AppTab.explore) {
          expect(find.byType(ExplorePage), findsOneWidget);
        } else {
          expect(
            tester
                .widget<TabPlaceholderPage>(find.byType(TabPlaceholderPage))
                .tab,
            tab,
          );
        }
      });
    }

    testWidgets('the flow link opens the flow over Dev tools, and closing '
        'it comes back', (tester) async {
      final router = await harness.pump(tester);
      await _openDevTools(tester, router);

      await _tap(tester, _flowLink);

      expect(locationOf(router), AppRoutes.devFlowPath);
      expect(find.byType(DevFlowPage), findsOneWidget);
      expect(find.byType(AppTabBar), findsNothing);

      await tester.tap(find.byIcon(AppIcons.x));
      await tester.pumpAndSettle();

      expect(find.byType(DevFlowPage), findsNothing);
      expect(locationOf(router), AppRoutes.devToolsPath);
      expect(find.byType(DevToolsPage), findsOneWidget);
    });

    testWidgets('the gallery link opens the gallery over Dev tools, and '
        'closing it comes back', (tester) async {
      final router = await harness.pump(tester);
      await _openDevTools(tester, router);

      await _tap(tester, _galleryLink);

      expect(locationOf(router), AppRoutes.devGalleryPath);
      expect(find.byType(GalleryPage), findsOneWidget);
      expect(find.byType(AppTabBar), findsNothing);

      await tester.tap(find.byIcon(AppIcons.x));
      await tester.pumpAndSettle();

      expect(find.byType(GalleryPage), findsNothing);
      expect(locationOf(router), AppRoutes.devToolsPath);
    });

    testWidgets('closing the gallery goes home when there is nothing to '
        'pop', (tester) async {
      final router = await harness.pump(tester);
      router.go(AppRoutes.devGalleryPath);
      await tester.pumpAndSettle();
      expect(find.byType(GalleryPage), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.x));
      await tester.pumpAndSettle();

      expect(find.byType(GalleryPage), findsNothing);
      expect(locationOf(router), AppRoutes.explorePath);
    });

    testWidgets('back goes home when there is nothing to pop', (tester) async {
      final router = await harness.pump(tester);
      await _openDevTools(tester, router);

      await tester.tap(find.byIcon(AppIcons.chevronLeft));
      await tester.pumpAndSettle();

      expect(find.byType(DevToolsPage), findsNothing);
      expect(locationOf(router), AppRoutes.explorePath);
      expect(selectedTab(tester), AppTab.explore);
    });

    testWidgets('"Simulate session expiry" calls the bootstrap service once '
        'per tap', (tester) async {
      final router = await harness.pump(tester);
      await _openDevTools(tester, router);

      await _tap(tester, _row('Simulate session expiry'));
      expect(harness.simulatedExpiries, 1);
      await _tap(tester, _row('Simulate session expiry'));
      expect(harness.simulatedExpiries, 2);
    });
  });
}
