import 'package:apply_uni_app/app/app.dart';
import 'package:apply_uni_app/app/bootstrap.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show Intl;

import '../features/auth/sign_in_test_setup.dart';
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
    registerFakeSignIn(sl);
  });

  tearDown(() async {
    Intl.defaultLocale = null;
    await sl.unregister<ConnectivityCubit>();
  });

  Future<GoRouter> pumpApp(
    WidgetTester tester,
    AppLanguage language,
  ) async {
    // The Claude Design frame at a pixel ratio of 1, so ScreenUtil scales by
    // exactly 1.
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    whenListen(
      localeCubit,
      const Stream<LocaleState>.empty(),
      initialState: LocaleState(language: language),
    );
    // A cold start with no saved session, as bootstrap builds it.
    final authBloc = AuthBloc(initial: const AuthState.unauthenticated());
    addTearDown(authBloc.close);
    final router = createSessionRouter(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
      authBloc: authBloc,
      onboarding: OnboardingStatus(seen: true),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      App(
        env: env,
        router: router,
        localeCubit: localeCubit,
        authBloc: authBloc,
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  TextDirection launchDirection(WidgetTester tester) =>
      Directionality.of(tester.element(find.byType(SignInPage)));

  String location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.toString();

  group('App', () {
    testWidgets('signed out, boots on Sign in in English, left to right', (
      tester,
    ) async {
      final router = await pumpApp(tester, AppLanguage.en);

      expect(location(router), AppRoutes.signInPath);
      expect(find.byType(SignInPage), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(launchDirection(tester), TextDirection.ltr);
    });

    testWidgets('signed out, boots on Sign in in Arabic, right to left', (
      tester,
    ) async {
      final router = await pumpApp(tester, AppLanguage.ar);

      expect(location(router), AppRoutes.signInPath);
      expect(find.text('مرحباً بعودتك'), findsOneWidget);
      expect(launchDirection(tester), TextDirection.rtl);
    });

    testWidgets('sets Intl.defaultLocale to ar in Arabic', (tester) async {
      await pumpApp(tester, AppLanguage.ar);

      expect(Intl.defaultLocale, 'ar');
    });

    testWidgets('sets Intl.defaultLocale to en in English', (tester) async {
      Intl.defaultLocale = 'ar';

      await pumpApp(tester, AppLanguage.en);

      expect(Intl.defaultLocale, 'en');
    });
  });
}
