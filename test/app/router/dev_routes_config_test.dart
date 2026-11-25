import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/app/router/shell_page.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/app_tab_bar.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/application_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/applications/applications_mocks.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

// The dev/prod router configs (T068, FR-049, SC-008).
//
// Already covered in `app_router_test.dart` ("dev routes" group and the
// per-tab loop), and not repeated here:
// - `AppRouter.create(flavor: Flavor.prod, dev: <DevRoutes>)` throws an
//   AssertionError;
// - in prod every tab placeholder gets a null `devEntry`;
// - with a DevRoutes, each tab's `devTabSubOf` route opens in its branch and
//   `/dev` covers the tab bar.

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// Every dev location: the root-navigator pages and one sub-screen per tab.
final List<String> _devLocations = [
  AppRoutes.devToolsPath,
  AppRoutes.devGalleryPath,
  AppRoutes.devFlowPath,
  for (final tab in AppTab.values) '${tab.path}/${AppRoutes.devTabSubPath}',
];

/// Whether [path] is under the Applications tab's one application route
/// (`/applications/:id`), which takes any word: there it is MA.7 (spec 007),
/// not the app's own not-found page.
bool _isApplicationLink(String path) =>
    path == '${AppTab.applications.path}/${AppRoutes.devTabSubPath}';

/// The text the test page at [location] shows.
String _pageText(String location) => 'page $location';

/// A root-navigator dev page at [path], named [name].
GoRoute _rootPage(String name, String path) => GoRoute(
  name: name,
  path: path,
  parentNavigatorKey: AppRouter.rootNavigatorKey,
  builder: (_, _) => Center(child: Text(_pageText(path))),
);

/// A stand-in for what `main_dev.dart` passes, at the real paths and names
/// (contracts/app-shell.md); the entry shows the real "Dev tools" label.
DevRoutes _testDevRoutes() => DevRoutes(
  routes: [
    _rootPage(AppRoutes.devTools, AppRoutes.devToolsPath),
    _rootPage(AppRoutes.devGallery, AppRoutes.devGalleryPath),
    _rootPage(AppRoutes.devFlow, AppRoutes.devFlowPath),
  ],
  tabSubRoutes: (tab) => [
    GoRoute(
      name: AppRoutes.devTabSubOf(tab.routeName),
      path: AppRoutes.devTabSubPath,
      builder: (_, _) => Center(
        child: Text(_pageText('${tab.path}/${AppRoutes.devTabSubPath}')),
      ),
    ),
  ],
  entry: (_) => Text(_en.devToolsLabel),
);

void main() {
  // The shell builder reads its ConnectivityCubit from the service locator,
  // so each test registers a mock there and removes it after.
  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
    // `/applications/<word>` builds MA.7, which makes its own cubit. The
    // word is not a number, so no use case is ever asked.
    final connectivity = MockGetConnectivityStatusUseCase();
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    sl.registerFactory<ApplicationDetailsCubit>(
      () => ApplicationDetailsCubit(
        getApplication: MockGetApplicationUseCase(),
        getLabels: MockGetApplicationLabelsUseCase(),
        getRows: MockGetUniversityRowsUseCase(),
        getConnectivity: connectivity,
      ),
    );
  });

  tearDown(() async {
    await sl.unregister<ApplicationDetailsCubit>();
    await sl.unregister<ConnectivityCubit>();
    await unregisterFakeExplore();
  });

  // One router per test: rootNavigatorKey is a static GlobalKey, so two
  // live routers would mount it twice.
  Future<GoRouter> pumpRouter(
    WidgetTester tester, {
    required Flavor flavor,
    DevRoutes? dev,
  }) async {
    final router = AppRouter.create(
      flavor: flavor,
      errorReporter: const NoopErrorReporter(),
      dev: dev,
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(router);
    return router;
  }

  String location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.path;

  // A prod build has no dev routes, so a dev location is the app's
  // NotFoundPage; under `/applications` it is MA.7, an application that
  // can't be found, over the tabs.
  void expectNotFound(String path) {
    if (_isApplicationLink(path)) {
      expect(find.byType(ApplicationDetailsPage), findsOneWidget);
      expect(find.byType(NotFoundPage), findsNothing);
      expect(find.byType(AppTabBar), findsNothing);
      return;
    }
    expect(find.byType(NotFoundPage), findsOneWidget);
    expect(find.byType(ShellPage), findsNothing);
  }

  group('prod config (dev: null)', () {
    for (final path in _devLocations) {
      testWidgets('$path, gone to, shows NotFoundPage', (tester) async {
        final router = await pumpRouter(tester, flavor: Flavor.prod);

        router.go(path);
        await tester.pumpAndSettle();

        expect(location(router), path);
        expectNotFound(path);
      });

      testWidgets('$path, as a typed location or link, shows NotFoundPage', (
        tester,
      ) async {
        final router = await pumpRouter(tester, flavor: Flavor.prod);

        await tester.binding.handlePushRoute(path);
        await tester.pumpAndSettle();

        expect(location(router), path);
        expectNotFound(path);
      });
    }

    testWidgets('no dev route name can be linked to', (tester) async {
      final router = await pumpRouter(tester, flavor: Flavor.prod);

      for (final name in [
        AppRoutes.devTools,
        AppRoutes.devGallery,
        AppRoutes.devFlow,
        for (final tab in AppTab.values) AppRoutes.devTabSubOf(tab.routeName),
      ]) {
        // go_router asserts on an unknown name, so goNamed can't reach it.
        expect(
          () => router.namedLocation(name),
          throwsA(isA<AssertionError>()),
          reason: name,
        );
      }
    });

    testWidgets('no tab root shows a Dev tools entry', (tester) async {
      final router = await pumpRouter(tester, flavor: Flavor.prod);

      for (final tab in AppTab.values) {
        router.go(tab.path);
        await tester.pumpAndSettle();

        if (tab == AppTab.explore) {
          expect(
            tester.widget<ExplorePage>(find.byType(ExplorePage)).devEntry,
            isNull,
          );
        } else {
          expect(
            tester
                .widget<TabPlaceholderPage>(find.byType(TabPlaceholderPage))
                .tab,
            tab,
          );
        }
        expect(find.text(_en.devToolsLabel), findsNothing, reason: tab.name);
      }
    });
  });

  group('dev config (Flavor.dev with DevRoutes)', () {
    // The control for the prod group: the same locations do resolve once
    // the dev routes are passed, so the prod NotFoundPage comes from their
    // absence, not from a wrong path.
    for (final path in _devLocations) {
      testWidgets('$path resolves to its page', (tester) async {
        final router = await pumpRouter(
          tester,
          flavor: Flavor.dev,
          dev: _testDevRoutes(),
        );

        await tester.binding.handlePushRoute(path);
        await tester.pumpAndSettle();

        expect(location(router), path);
        expect(find.text(_pageText(path)), findsOneWidget);
        expect(find.byType(NotFoundPage), findsNothing);
        // Tab sub-screens sit in their branch, above the tab bar; the
        // others are on the root navigator and cover it (FR-034).
        final inTab = AppTab.values.any((tab) => path.startsWith(tab.path));
        expect(find.byType(AppTabBar), inTab ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('the root-navigator dev routes resolve by name', (
      tester,
    ) async {
      final router = await pumpRouter(
        tester,
        flavor: Flavor.dev,
        dev: _testDevRoutes(),
      );

      expect(
        router.namedLocation(AppRoutes.devTools),
        AppRoutes.devToolsPath,
      );
      expect(
        router.namedLocation(AppRoutes.devGallery),
        AppRoutes.devGalleryPath,
      );
      expect(router.namedLocation(AppRoutes.devFlow), AppRoutes.devFlowPath);
    });

    testWidgets('every tab placeholder shows the Dev tools entry', (
      tester,
    ) async {
      final router = await pumpRouter(
        tester,
        flavor: Flavor.dev,
        dev: _testDevRoutes(),
      );

      for (final tab in AppTab.values) {
        router.go(tab.path);
        await tester.pumpAndSettle();

        expect(find.text(_en.devToolsLabel), findsOneWidget, reason: tab.name);
      }
    });
  });
}
