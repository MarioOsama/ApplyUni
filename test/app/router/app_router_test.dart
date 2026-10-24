import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/route_guard.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/widgets/offline_banner.dart';
import 'package:apply_uni_app/features/home/presentation/pages/home_page.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

/// A guard whose decision is supplied by the test, and which counts how
/// often the router consults it.
class _FakeGuard implements RouteGuard {
  _FakeGuard(this._decide);

  final String? Function(GoRouterState state) _decide;

  int calls = 0;

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    calls++;
    return _decide(state);
  }
}

/// Redirects only from home: redirecting every location would loop until
/// go_router's redirect limit.
String? Function(GoRouterState) _fromHomeTo(String target) =>
    (state) => state.uri.path == AppRoutes.homePath ? target : null;

void main() {
  late MockConnectivityCubit connectivityCubit;

  // The home route builder reads its ConnectivityCubit from the service
  // locator, so each test registers a mock there and removes it after;
  // otherwise the next test's registration would fail as a duplicate.
  setUp(() {
    connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
  });

  tearDown(() => sl.unregister<ConnectivityCubit>());

  // Prod: the dev flavor's language switch would need a LocaleCubit above
  // the page, which is irrelevant to routing.
  GoRouter createRouter({
    List<RouteGuard> guards = const [],
    Listenable? refreshListenable,
  }) {
    final router = AppRouter.create(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
      guards: guards,
      refreshListenable: refreshListenable,
    );
    addTearDown(router.dispose);
    return router;
  }

  String location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.path;

  group('AppRouter', () {
    testWidgets('launches on HomePage', (tester) async {
      final router = createRouter();
      await tester.pumpRouterApp(router);

      expect(location(router), AppRoutes.homePath);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('the home route provides a ConnectivityCubit', (tester) async {
      final router = createRouter();
      await tester.pumpRouterApp(router);

      final home = tester.element(find.byType(HomePage));
      expect(BlocProvider.of<ConnectivityCubit>(home), same(connectivityCubit));
    });

    testWidgets('home shows the offline banner when offline', (tester) async {
      whenListen(
        connectivityCubit,
        const Stream<ConnectivityState>.empty(),
        initialState: const ConnectivityState(
          status: ConnectivityStatus.offline,
        ),
      );
      final router = createRouter();
      await tester.pumpRouterApp(router);

      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.text("You're offline"), findsOneWidget);
    });

    testWidgets('an unknown location shows NotFoundPage', (tester) async {
      final router = createRouter();
      await tester.pumpRouterApp(router);

      router.go('/does-not-exist');
      await tester.pumpAndSettle();

      expect(find.byType(NotFoundPage), findsOneWidget);
      expect(find.byType(HomePage), findsNothing);
    });

    testWidgets('a guard redirect is followed to its target', (tester) async {
      final router = createRouter(guards: [_FakeGuard(_fromHomeTo('/x'))]);
      await tester.pumpRouterApp(router);

      // `/x` has no route, so the target is rendered by the error builder.
      expect(location(router), '/x');
      expect(find.byType(NotFoundPage), findsOneWidget);
    });

    testWidgets('with two guards, the first non-null result wins', (
      tester,
    ) async {
      final router = createRouter(
        guards: [_FakeGuard(_fromHomeTo('/x')), _FakeGuard(_fromHomeTo('/y'))],
      );
      await tester.pumpRouterApp(router);

      expect(location(router), '/x');
    });

    testWidgets('guards run in order: a null result defers to the next one', (
      tester,
    ) async {
      final router = createRouter(
        guards: [_FakeGuard((_) => null), _FakeGuard(_fromHomeTo('/y'))],
      );
      await tester.pumpRouterApp(router);

      expect(location(router), '/y');
    });

    testWidgets('a guard returning null does not redirect', (tester) async {
      final guard = _FakeGuard((_) => null);
      final router = createRouter(guards: [guard]);
      await tester.pumpRouterApp(router);

      expect(guard.calls, greaterThan(0));
      expect(location(router), AppRoutes.homePath);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('a refreshListenable change re-evaluates the guards', (
      tester,
    ) async {
      final redirectEnabled = ValueNotifier<bool>(false);
      addTearDown(redirectEnabled.dispose);
      final guard = _FakeGuard(
        (state) => redirectEnabled.value ? _fromHomeTo('/x')(state) : null,
      );
      final router = createRouter(
        guards: [guard],
        refreshListenable: redirectEnabled,
      );
      await tester.pumpRouterApp(router);
      expect(location(router), AppRoutes.homePath);
      final callsBefore = guard.calls;

      redirectEnabled.value = true;
      await tester.pumpAndSettle();

      expect(guard.calls, greaterThan(callsBefore));
      expect(location(router), '/x');
      expect(find.byType(NotFoundPage), findsOneWidget);
    });

    group('deep links (FR-032)', () {
      testWidgets('a platform-pushed `/` shows HomePage', (tester) async {
        final router = createRouter();
        await tester.pumpRouterApp(router);
        // Leave home first, so the push is what brings HomePage back.
        router.go('/missing');
        await tester.pumpAndSettle();
        expect(find.byType(HomePage), findsNothing);

        await tester.binding.handlePushRoute(AppRoutes.homePath);
        await tester.pumpAndSettle();

        expect(location(router), AppRoutes.homePath);
        expect(find.byType(HomePage), findsOneWidget);
      });

      testWidgets('a platform-pushed unknown path shows NotFoundPage', (
        tester,
      ) async {
        final router = createRouter();
        await tester.pumpRouterApp(router);

        await tester.binding.handlePushRoute('/nope');
        await tester.pumpAndSettle();

        expect(location(router), '/nope');
        expect(find.byType(NotFoundPage), findsOneWidget);
      });
    });
  });
}
