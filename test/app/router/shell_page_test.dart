import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/shell_page.dart';
import 'package:apply_uni_app/core/widgets/app_shell_scaffold.dart';
import 'package:apply_uni_app/core/widgets/app_tab_bar.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump_app.dart';

/// The text a branch's root page shows, so tests can tell the pages apart.
String _rootText(AppTab tab) => '${tab.name} root';

/// The text a branch's child page shows.
String _childText(AppTab tab) => '${tab.name} child';

/// A router with one branch per [AppTab], each a root page plus one `child`
/// sub-route, wrapped in [ShellPage] the way the app's router wraps it.
///
/// It stands alone rather than using `AppRouter.create`, so these tests pin
/// [ShellPage]'s own binding; the full shell suite runs against the real
/// router (T067).
GoRouter _router({
  Widget? exploreBar,
  Widget Function(BuildContext, Widget)? savedBottom,
}) => GoRouter(
  initialLocation: AppTab.explore.path,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => ShellPage(
        navigationShell: shell,
        exploreBar: exploreBar,
        savedBottom: savedBottom,
      ),
      branches: [
        for (final tab in AppTab.values)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: tab.path,
                builder: (_, _) => Center(child: Text(_rootText(tab))),
                routes: [
                  GoRoute(
                    path: 'child',
                    builder: (_, _) => Center(child: Text(_childText(tab))),
                  ),
                ],
              ),
            ],
          ),
      ],
    ),
  ],
);

/// Pumps a fresh router in [locale] and returns it; the test disposes it.
Future<GoRouter> _pumpShell(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Widget? exploreBar,
  Widget Function(BuildContext, Widget)? savedBottom,
}) async {
  final router = _router(exploreBar: exploreBar, savedBottom: savedBottom);
  addTearDown(router.dispose);
  await tester.pumpRouterApp(router, locale: locale);
  return router;
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  group('ShellPage', () {
    for (final (locale, l10n) in [
      (const Locale('en'), en),
      (const Locale('ar'), ar),
    ]) {
      testWidgets('shows the tabs in AppTab order with ${locale.languageCode} '
          'labels', (tester) async {
        await _pumpShell(tester, locale: locale);

        final scaffold = tester.widget<AppShellScaffold>(
          find.byType(AppShellScaffold),
        );
        expect(scaffold.tabs, [
          for (final tab in AppTab.values)
            AppTabItem(icon: tab.icon, label: tab.label(l10n)),
        ]);
        expect(scaffold.currentIndex, AppTab.explore.index);

        // On screen the order runs start to end, so it mirrors in Arabic.
        final xs = [
          for (final tab in AppTab.values)
            tester.getCenter(find.text(tab.label(l10n))).dx,
        ];
        final startToEnd = locale.languageCode == 'ar'
            ? xs.reversed.toList()
            : xs;
        expect(startToEnd, orderedEquals([...startToEnd]..sort()));
      });
    }

    testWidgets('tapping a tab switches to its branch', (tester) async {
      await _pumpShell(tester);
      expect(find.text(_rootText(AppTab.explore)), findsOneWidget);

      await tester.tap(find.text(en.tabSaved));
      await tester.pumpAndSettle();

      expect(find.text(_rootText(AppTab.saved)), findsOneWidget);
      expect(find.text(_rootText(AppTab.explore)), findsNothing);
      expect(
        tester
            .widget<AppShellScaffold>(find.byType(AppShellScaffold))
            .currentIndex,
        AppTab.saved.index,
      );
    });

    testWidgets('re-tapping the active tab on a sub-screen returns to its '
        'root', (tester) async {
      final router = await _pumpShell(tester);
      router.go('${AppTab.saved.path}/child');
      await tester.pumpAndSettle();
      expect(find.text(_childText(AppTab.saved)), findsOneWidget);

      await tester.tap(find.text(en.tabSaved));
      await tester.pumpAndSettle();

      expect(find.text(_rootText(AppTab.saved)), findsOneWidget);
      expect(find.text(_childText(AppTab.saved)), findsNothing);
    });

    testWidgets('system back at a non-Explore tab root goes to Explore', (
      tester,
    ) async {
      final router = await _pumpShell(tester);
      router.go(AppTab.applications.path);
      await tester.pumpAndSettle();
      expect(find.text(_rootText(AppTab.applications)), findsOneWidget);

      final handled = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(handled, isTrue);
      expect(find.text(_rootText(AppTab.explore)), findsOneWidget);
      expect(find.text(_rootText(AppTab.applications)), findsNothing);
    });

    testWidgets('system back at the Explore root is left to the system', (
      tester,
    ) async {
      await _pumpShell(tester);

      // False tells the platform nothing handled it, so it closes the app.
      final handled = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(handled, isFalse);
      expect(find.text(_rootText(AppTab.explore)), findsOneWidget);
    });
  });

  group('the Explore bar (spec 006, AP.5)', () {
    const bar = SizedBox(key: Key('bar'), height: 60);

    AppShellScaffold shell(WidgetTester tester) =>
        tester.widget<AppShellScaffold>(find.byType(AppShellScaffold));

    testWidgets("sits above the tab bar on Explore's root and its "
        'sub-screens, and on no other tab (FR-006)', (tester) async {
      final router = await _pumpShell(tester, exploreBar: bar);
      expect(shell(tester).aboveTabBar, same(bar));
      expect(
        tester.getRect(find.byKey(const Key('bar'))).bottom,
        moreOrLessEquals(tester.getRect(find.byType(AppTabBar)).top),
      );

      router.go('${AppTab.explore.path}/child');
      await tester.pumpAndSettle();
      expect(find.text(_childText(AppTab.explore)), findsOneWidget);
      expect(find.byKey(const Key('bar')), findsOneWidget);

      for (final tab in AppTab.values.skip(1)) {
        await tester.tap(find.text(tab.label(en)));
        await tester.pumpAndSettle();
        expect(shell(tester).aboveTabBar, isNull, reason: tab.name);
        expect(find.byKey(const Key('bar')), findsNothing, reason: tab.name);
      }

      await tester.tap(find.text(AppTab.explore.label(en)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bar')), findsOneWidget);
    });

    testWidgets('without one, nothing above the tab bar', (tester) async {
      await _pumpShell(tester);
      expect(shell(tester).aboveTabBar, isNull);
    });
  });

  group("Saved's bottom slot (spec 006, F.2)", () {
    // Stands in for the Compare bar.
    Widget replacing(BuildContext context, Widget tabBar) =>
        const SizedBox(key: Key('compare'), height: 60);

    testWidgets('replaces the tab bar on Saved, and only on Saved', (
      tester,
    ) async {
      await _pumpShell(tester, savedBottom: replacing);
      expect(find.byType(AppTabBar), findsOneWidget);
      expect(find.byKey(const Key('compare')), findsNothing);

      await tester.tap(find.text(en.tabSaved));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('compare')), findsOneWidget);
      expect(find.byType(AppTabBar), findsNothing);
      expect(find.text(_rootText(AppTab.saved)), findsOneWidget);
    });

    testWidgets('the other tabs keep the tab bar', (tester) async {
      final router = await _pumpShell(tester, savedBottom: replacing);
      for (final tab in AppTab.values.where((t) => t != AppTab.saved)) {
        router.go(tab.path);
        await tester.pumpAndSettle();
        expect(find.byType(AppTabBar), findsOneWidget, reason: tab.name);
        expect(find.byKey(const Key('compare')), findsNothing);
      }
    });

    testWidgets('one that returns the tab bar leaves Saved as without it, '
        'and the tab bar still switches tabs', (tester) async {
      await _pumpShell(tester, savedBottom: (_, tabBar) => tabBar);
      await tester.tap(find.text(en.tabSaved));
      await tester.pumpAndSettle();
      expect(find.byType(AppTabBar), findsOneWidget);

      await tester.tap(find.text(en.tabExplore));
      await tester.pumpAndSettle();
      expect(find.text(_rootText(AppTab.explore)), findsOneWidget);
    });

    testWidgets('without one, Saved shows the tab bar', (tester) async {
      await _pumpShell(tester);
      await tester.tap(find.text(en.tabSaved));
      await tester.pumpAndSettle();
      expect(find.byType(AppTabBar), findsOneWidget);
    });
  });
}
