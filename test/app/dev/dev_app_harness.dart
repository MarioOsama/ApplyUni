import 'package:apply_uni_app/app/app.dart';
import 'package:apply_uni_app/app/dev/dev_routes_factory.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/widgets/app_tab_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_social_auth_service.dart';
import '../../helpers/mocks.dart';

/// The real dev app, for the Dev tools tests: the [App] widget, a real
/// [LocaleCubit] and the router `main_dev.dart` builds
/// (`createDevRoutes`, with [DevServices] that count the simulated
/// expiries).
///
/// The real [App] is used rather than `pumpRouterApp` because the Dev tools
/// page's language switch reads the app-wide [LocaleCubit], which only
/// [App] provides, and because the switch must change the whole app.
class DevAppHarness {
  /// The use case the real [LocaleCubit] saves a language choice through.
  final MockSetLanguageUseCase setLanguage = MockSetLanguageUseCase();

  final MockResolveInitialLanguageUseCase _resolveLanguage =
      MockResolveInitialLanguageUseCase();

  /// The app-wide cubit the Dev tools page switches; set by [pump].
  late LocaleCubit localeCubit;

  /// How many times Dev tools simulated a session expiry.
  int simulatedExpiries = 0;

  /// Registers the fallbacks for `any()` and the shell's connectivity
  /// cubit. Call it from `setUp`; [tearDown] undoes it.
  void setUp() {
    registerFallbackValue(AppLanguage.en);
    registerFallbackValue(<Locale>[]);
    // One harness serves a whole test file, so clear the last test's calls.
    reset(setLanguage);
    simulatedExpiries = 0;
    when(() => setLanguage(any())).thenAnswer((_) async => right(unit));

    // The shell builder reads its ConnectivityCubit from the service
    // locator, and launch opens the shell before any dev route.
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
  }

  /// Undoes [setUp] and resets what [App] sets globally.
  Future<void> tearDown() async {
    Intl.defaultLocale = null;
    await sl.unregister<ConnectivityCubit>();
    await unregisterFakeExplore();
  }

  /// Pumps the dev app in [language] on a [size] screen at [textScale],
  /// settles on Explore, and returns its router.
  ///
  /// One router per test: `AppRouter.rootNavigatorKey` is a static
  /// `GlobalKey`, so two live routers would mount it twice.
  Future<GoRouter> pump(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.en,
    Size size = const Size(402, 874),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // App takes the text scale from the platform, as on a device.
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    when(() => _resolveLanguage(any())).thenAnswer((_) async => language);
    localeCubit = LocaleCubit(
      resolveInitialLanguage: _resolveLanguage,
      setLanguage: setLanguage,
      logger: MockAppLogger(),
    );
    addTearDown(localeCubit.close);
    await localeCubit.init(const []);

    final router = AppRouter.create(
      flavor: Flavor.dev,
      errorReporter: const NoopErrorReporter(),
      dev: createDevRoutes(
        DevServices(
          simulateSessionExpiry: () => simulatedExpiries++,
          socialAuth: FakeSocialAuthService(),
        ),
      ),
    );
    addTearDown(router.dispose);
    // No session guard, so launch opens Explore; the guard's dev-route rule
    // is tested in auth_guard_test.dart.
    final authBloc = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(authBloc.close);

    await tester.pumpWidget(
      App(
        env: Env.fromMap(
          const {'FLAVOR': 'dev', 'API_BASE_URL': 'https://api.example.com'},
          expected: Flavor.dev,
        ),
        router: router,
        localeCubit: localeCubit,
        authBloc: authBloc,
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }
}

/// The path of the top-most page.
///
/// Read from the top route's state rather than the router's configuration:
/// a push doesn't change the configuration's URI
/// (`GoRouter.optionURLReflectsImperativeAPIs` is false), so that would
/// still name the page below a pushed one.
String locationOf(GoRouter router) => router.state.uri.path;

/// The tab the tab bar shows as selected.
AppTab selectedTab(WidgetTester tester) =>
    AppTab.values[tester
        .widget<AppTabBar>(find.byType(AppTabBar))
        .currentIndex];
