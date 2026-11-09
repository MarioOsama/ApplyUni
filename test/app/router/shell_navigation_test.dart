import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_app_bar.dart';
import 'package:apply_uni_app/core/widgets/app_scaffold.dart';
import 'package:apply_uni_app/core/widgets/app_tab_bar.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_explore.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

// The shell suite (T067, US3, SC-007), run against the real router from
// `AppRouter.create`. `shell_page_test.dart` pins ShellPage's own binding on
// a standalone router; this file drives the whole shell the way the dev
// build does, with a stand-in for the dev routes that `main_dev.dart`
// passes in.

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

const _flowText = 'dev flow';

/// Sub-screen text for [tab], so a test can tell which branch it is in.
String _subText(AppTab tab) => '${tab.name} dev sub';

/// A stand-in for what `main_dev.dart` passes: a `/dev` page, a `/dev/flow`
/// screen on the root navigator, and a back-NavBar sub-screen in each tab,
/// named and placed as the real ones are (contracts/app-shell.md).
DevRoutes _testDevRoutes() => DevRoutes(
  routes: [
    GoRoute(
      name: AppRoutes.devTools,
      path: AppRoutes.devToolsPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => const AppScaffold(body: Text('dev tools')),
    ),
    GoRoute(
      name: AppRoutes.devFlow,
      path: AppRoutes.devFlowPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, _) => AppScaffold(
        navBar: AppAppBar.modal(
          title: 'Flow',
          close: true,
          onBack: () => context.pop(),
        ),
        body: const Text(_flowText),
      ),
    ),
  ],
  tabSubRoutes: (tab) => [
    GoRoute(
      name: AppRoutes.devTabSubOf(tab.routeName),
      path: AppRoutes.devTabSubPath,
      builder: (context, _) => AppScaffold(
        navBar: AppAppBar.back(
          title: '${tab.name} sub',
          onBack: () => context.pop(),
        ),
        body: Text(_subText(tab)),
      ),
    ),
  ],
  entry: (_) => const SizedBox.shrink(),
);

/// Finds [finder] inside the tab bar only: the active placeholder's large
/// NavBar repeats its tab's label and icon.
Finder _inTabBar(Finder finder) =>
    find.descendant(of: find.byType(AppTabBar), matching: finder);

/// The tab-bar item labelled with [tab]'s label in [l10n].
Finder _tabItem(AppTab tab, [AppLocalizations? l10n]) =>
    _inTabBar(find.text(tab.label(l10n ?? _en)));

void main() {
  // The shell builder reads its ConnectivityCubit from the service locator,
  // so each test registers a mock there and removes it after.
  setUp(() {
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
  });

  tearDown(() async {
    await sl.unregister<ConnectivityCubit>();
    await unregisterFakeExplore();
  });

  // One router per test: rootNavigatorKey is a static GlobalKey, so two
  // live routers would mount it twice.
  Future<GoRouter> pumpShell(WidgetTester tester) async {
    final router = AppRouter.create(
      flavor: Flavor.dev,
      errorReporter: const NoopErrorReporter(),
      dev: _testDevRoutes(),
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(router);
    return router;
  }

  String location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.path;

  int selectedIndex(WidgetTester tester) =>
      tester.widget<AppTabBar>(find.byType(AppTabBar)).currentIndex;

  /// The onstage tab root's tab, which fails if there isn't exactly one.
  /// Explore's root is the catalogue page since spec 005; the other tabs
  /// still show their placeholder.
  AppTab shownTab(WidgetTester tester) {
    final explore = find.byType(ExplorePage);
    final placeholder = find.byType(TabPlaceholderPage);
    expect(
      explore.evaluate().length + placeholder.evaluate().length,
      1,
      reason: 'exactly one tab root onstage',
    );
    if (explore.evaluate().isNotEmpty) return AppTab.explore;
    return tester.widget<TabPlaceholderPage>(placeholder).tab;
  }

  Future<void> tapTab(WidgetTester tester, AppTab tab) async {
    await tester.tap(_tabItem(tab));
    await tester.pumpAndSettle();
  }

  /// Opens [tab]'s dev sub-screen inside its branch.
  Future<void> openSub(WidgetTester tester, GoRouter router, AppTab tab) async {
    router.goNamed(AppRoutes.devTabSubOf(tab.routeName));
    await tester.pumpAndSettle();
    expect(find.text(_subText(tab)), findsOneWidget);
  }

  /// Expects [tab] to be selected and showing its root placeholder.
  void expectAtRoot(WidgetTester tester, GoRouter router, AppTab tab) {
    expect(location(router), tab.path);
    expect(selectedIndex(tester), tab.index);
    expect(shownTab(tester), tab);
    expect(find.text(_subText(tab)), findsNothing);
  }

  /// Expects [tab] to be selected and showing its dev sub-screen.
  void expectOnSub(WidgetTester tester, GoRouter router, AppTab tab) {
    expect(location(router), '${tab.path}/${AppRoutes.devTabSubPath}');
    expect(selectedIndex(tester), tab.index);
    expect(find.text(_subText(tab)), findsOneWidget);
    expect(find.byType(TabPlaceholderPage), findsNothing);
    expect(find.byType(ExplorePage), findsNothing);
  }

  group('shell navigation', () {
    testWidgets('launches from / to Explore, with the four tabs in order and '
        'Explore active in Raspberry Deep (US3 #1)', (tester) async {
      final router = await pumpShell(tester);

      expectAtRoot(tester, router, AppTab.explore);

      final bar = tester.widget<AppTabBar>(find.byType(AppTabBar));
      expect(bar.items, [
        for (final tab in AppTab.values)
          AppTabItem(icon: tab.icon, label: tab.label(_en)),
      ]);
      expect(
        [for (final item in bar.items) item.icon],
        [
          AppIcons.compass,
          AppIcons.heart,
          AppIcons.fileText,
          AppIcons.circleUser,
        ],
      );

      // Start to end on screen, which is left to right in English.
      final xs = [
        for (final tab in AppTab.values) tester.getCenter(_tabItem(tab)).dx,
      ];
      expect(xs, orderedEquals([...xs]..sort()));

      for (final tab in AppTab.values) {
        final color = tab == AppTab.explore
            ? AppColors.raspberryDeep
            : AppColors.slate;
        expect(
          tester.widget<Icon>(_inTabBar(find.byIcon(tab.icon))).color,
          color,
          reason: '${tab.name} icon',
        );
        expect(
          tester.widget<Text>(_tabItem(tab)).style?.color,
          color,
          reason: '${tab.name} label',
        );
      }
    });

    testWidgets('a branch keeps its sub-screen across a tab switch (US3 #3)', (
      tester,
    ) async {
      final router = await pumpShell(tester);
      await openSub(tester, router, AppTab.explore);

      await tapTab(tester, AppTab.saved);
      expectAtRoot(tester, router, AppTab.saved);

      await tapTab(tester, AppTab.explore);
      expectOnSub(tester, router, AppTab.explore);

      // The root is still underneath: the stack survived, not just the page.
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expectAtRoot(tester, router, AppTab.explore);
    });

    testWidgets('the stacks of two tabs survive 10 consecutive tab switches '
        '(SC-007)', (tester) async {
      final router = await pumpShell(tester);
      await openSub(tester, router, AppTab.explore);
      await openSub(tester, router, AppTab.applications);

      // Ten switches, through tabs with and without a pushed sub-screen.
      const order = [
        AppTab.saved,
        AppTab.explore,
        AppTab.applications,
        AppTab.profile,
        AppTab.explore,
        AppTab.saved,
        AppTab.applications,
        AppTab.explore,
        AppTab.profile,
        AppTab.applications,
      ];
      for (final tab in order) {
        await tapTab(tester, tab);
        if (tab == AppTab.explore || tab == AppTab.applications) {
          expectOnSub(tester, router, tab);
        } else {
          expectAtRoot(tester, router, tab);
        }
      }

      // Each branch still pops to its own root.
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expectAtRoot(tester, router, AppTab.applications);

      await tapTab(tester, AppTab.explore);
      expectOnSub(tester, router, AppTab.explore);
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expectAtRoot(tester, router, AppTab.explore);
    });

    group('back on a sub-screen pops within the branch (US3 #4)', () {
      testWidgets('with system back', (tester) async {
        final router = await pumpShell(tester);
        await openSub(tester, router, AppTab.saved);

        expect(await tester.binding.handlePopRoute(), isTrue);
        await tester.pumpAndSettle();

        // Saved's root, not Explore: the branch popped, the shell didn't.
        expectAtRoot(tester, router, AppTab.saved);
      });

      testWidgets('with the NavBar back chevron', (tester) async {
        final router = await pumpShell(tester);
        await openSub(tester, router, AppTab.saved);

        await tester.tap(find.byIcon(AppIcons.chevronLeft));
        await tester.pumpAndSettle();

        expectAtRoot(tester, router, AppTab.saved);
      });
    });

    group('back at a tab root (US3 #5)', () {
      testWidgets('at the Saved root goes to Explore', (tester) async {
        final router = await pumpShell(tester);
        await tapTab(tester, AppTab.saved);

        expect(await tester.binding.handlePopRoute(), isTrue);
        await tester.pumpAndSettle();

        expectAtRoot(tester, router, AppTab.explore);
      });

      testWidgets('at the Explore root is left to the system', (tester) async {
        final router = await pumpShell(tester);

        // False tells the platform nothing handled it, so it closes the app.
        expect(await tester.binding.handlePopRoute(), isFalse);
        await tester.pumpAndSettle();

        expectAtRoot(tester, router, AppTab.explore);
      });
    });

    testWidgets('re-tapping the active tab on a sub-screen returns to its '
        'root (US3 #7)', (tester) async {
      final router = await pumpShell(tester);
      await openSub(tester, router, AppTab.applications);

      await tapTab(tester, AppTab.applications);

      expectAtRoot(tester, router, AppTab.applications);
      // The sub-screen was removed, not hidden: back now goes to Explore.
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expectAtRoot(tester, router, AppTab.explore);
    });

    testWidgets('a flow from Applications covers the tab bar, and back '
        'returns to Applications (US3 #6)', (tester) async {
      final router = await pumpShell(tester);
      await tapTab(tester, AppTab.applications);

      unawaited(router.push<void>(AppRoutes.devFlowPath));
      await tester.pumpAndSettle();

      expect(find.text(_flowText), findsOneWidget);
      expect(find.byType(AppTabBar), findsNothing);
      expect(
        Navigator.of(tester.element(find.text(_flowText))),
        same(AppRouter.rootNavigatorKey.currentState),
      );

      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();

      expect(find.text(_flowText), findsNothing);
      expectAtRoot(tester, router, AppTab.applications);
    });

    testWidgets('rapid taps end on the last tapped tab, with no duplicate '
        'pages', (tester) async {
      final router = await pumpShell(tester);

      const taps = [
        AppTab.saved,
        AppTab.profile,
        AppTab.applications,
        AppTab.saved,
        AppTab.applications,
        AppTab.applications,
      ];
      for (final tab in taps) {
        await tester.tap(_tabItem(tab));
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expectAtRoot(tester, router, AppTab.applications);
      // Every visited branch holds its root page exactly once, onstage or
      // not.
      for (final tab in AppTab.values) {
        expect(
          find.byWidgetPredicate(
            (w) => tab == AppTab.explore
                ? w is ExplorePage
                : w is TabPlaceholderPage && w.tab == tab,
            skipOffstage: false,
          ),
          findsOneWidget,
          reason: tab.name,
        );
      }
    });

    testWidgets('switching to Arabic keeps the tab and its sub-screen, '
        'mirrors the tabs and points back right (US3 #8)', (tester) async {
      final router = await pumpShell(tester);
      await openSub(tester, router, AppTab.saved);
      expect(
        find.descendant(
          of: find.byIcon(AppIcons.chevronLeft),
          matching: find.byType(Transform),
        ),
        findsNothing,
      );

      // The same router re-pumped in Arabic, as LocaleCubit rebuilds the
      // app.
      await tester.pumpRouterApp(router, locale: const Locale('ar'));

      expectOnSub(tester, router, AppTab.saved);
      // Start to end on screen, which is right to left in Arabic.
      final xs = [
        for (final tab in AppTab.values)
          tester.getCenter(_tabItem(tab, _ar)).dx,
      ];
      expect(xs, orderedEquals(([...xs]..sort()).reversed));
      expect(
        find.descendant(
          of: find.byIcon(AppIcons.chevronLeft),
          matching: find.byType(Transform),
        ),
        findsOneWidget,
      );

      // The history came along too: back still pops to Saved's root.
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expectAtRoot(tester, router, AppTab.saved);
    });
  });
}
