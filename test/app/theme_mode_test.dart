import 'package:apply_uni_app/app/app.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show Intl;

import '../features/auth/auth_bloc_setup.dart';
import '../helpers/fake_explore.dart';
import '../helpers/mocks.dart';

void main() {
  late MockLocaleCubit localeCubit;
  late Env env;

  setUp(() {
    localeCubit = MockLocaleCubit();
    env = Env.fromMap(
      const {'FLAVOR': 'prod', 'API_BASE_URL': 'https://api.example.com'},
      expected: Flavor.prod,
    );
    // The real router's shell reads its ConnectivityCubit from the service
    // locator; tearDown removes it so tests don't leak into each
    // other.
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
    Intl.defaultLocale = null;
    await sl.unregister<ConnectivityCubit>();
    await unregisterFakeExplore();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Widget Function(Widget child)? lifecycleBinding,
  }) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    whenListen(
      localeCubit,
      const Stream<LocaleState>.empty(),
      initialState: const LocaleState(),
    );
    final router = AppRouter.create(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
    );
    addTearDown(router.dispose);
    // No session guard: these tests are about the theme of the shell.
    final authBloc = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(authBloc.close);

    await tester.pumpWidget(
      App(
        env: env,
        router: router,
        localeCubit: localeCubit,
        authBloc: authBloc,
        lifecycleBinding: lifecycleBinding,
      ),
    );
    await tester.pumpAndSettle();
  }

  // FR-033: V1 is light only, so a dark system setting must not reach the
  // app.
  group('App in system dark mode', () {
    testWidgets('configures MaterialApp as light only', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await pumpApp(tester);

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.theme?.brightness, Brightness.light);
      expect(app.darkTheme, isNull);
      expect(app.themeMode, ThemeMode.light);
    });

    testWidgets('renders the launch tab with the light theme', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await pumpApp(tester);

      final tabContext = tester.element(find.byType(ExplorePage));
      // Guards the test itself: the platform really reports dark here.
      expect(MediaQuery.platformBrightnessOf(tabContext), Brightness.dark);
      expect(Theme.of(tabContext).brightness, Brightness.light);
    });
  });

  // Spec 008 R19: the notifications binding sits above the router, inside
  // the session's bloc, so it can read who is signed in.
  group('App with a lifecycle binding', () {
    testWidgets('puts it above the app and below the session bloc', (
      tester,
    ) async {
      const key = Key('binding');
      await pumpApp(
        tester,
        lifecycleBinding: (child) => KeyedSubtree(key: key, child: child),
      );

      expect(
        find.descendant(
          of: find.byKey(key),
          matching: find.byType(MaterialApp),
        ),
        findsOneWidget,
      );
      expect(
        tester.element(find.byKey(key)).read<AuthBloc>(),
        isA<AuthBloc>(),
      );
    });

    testWidgets('without one the app is as before', (tester) async {
      await pumpApp(tester);

      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
