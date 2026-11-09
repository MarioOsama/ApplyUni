import 'package:apply_uni_app/app/app.dart';
import 'package:apply_uni_app/app/bootstrap.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/session_at_launch.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show Intl;

import '../features/auth/auth_bloc_setup.dart';
import '../features/auth/auth_samples.dart';
import '../features/auth/sign_in_test_setup.dart';
import '../helpers/fake_explore.dart';
import '../helpers/mocks.dart';

final _en = AppLocalizationsEn();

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
    registerFakeSignIn(sl);
  });

  tearDown(() async {
    Intl.defaultLocale = null;
    await sl.unregister<ConnectivityCubit>();
    await unregisterFakeExplore();
  });

  Future<GoRouter> pumpApp(
    WidgetTester tester,
    AppLanguage language, {
    // A cold start with no saved session, as bootstrap builds it.
    SessionAtLaunch session = const SessionAtLaunch(
      authState: AuthState.unauthenticated(),
      onboardingSeen: true,
    ),
    void Function(GoRouter router)? onRouter,
    bool settle = true,
  }) async {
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
    final authBloc = testAuthBloc(session.authState);
    addTearDown(authBloc.close);
    final router = createSessionRouter(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
      authBloc: authBloc,
      onboarding: OnboardingStatus(seen: session.onboardingSeen),
    );
    addTearDown(router.dispose);
    onRouter?.call(router);

    await tester.pumpWidget(
      App(
        env: env,
        router: router,
        localeCubit: localeCubit,
        authBloc: authBloc,
      ),
    );
    if (settle) await tester.pumpAndSettle();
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

  group('launch (US3)', () {
    testWidgets('a saved, valid session: the first frame is Explore and no '
        'frame ever shows Sign in (FR-017, SC-002)', (tester) async {
      final locations = <String>[];
      await pumpApp(
        tester,
        AppLanguage.en,
        session: SessionAtLaunch.from(SignedInAtLaunch(sampleSession)),
        onRouter: (router) => router.routerDelegate.addListener(
          () => locations.add(location(router)),
        ),
        settle: false,
      );

      // The first frame, before anything settles.
      expect(locations, isNotEmpty);
      expect(locations.first, AppRoutes.explorePath);
      expect(find.byType(SignInPage), findsNothing);
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(SignInPage), findsNothing, reason: 'frame $frame');
      }
      await tester.pumpAndSettle();
      expect(locations, everyElement(isNot(startsWith(AppRoutes.signInPath))));
      expect(locations.last, AppRoutes.explorePath);
    });

    testWidgets('an expired session opens Sign in with the expired '
        'message', (tester) async {
      final router = await pumpApp(
        tester,
        AppLanguage.en,
        session: SessionAtLaunch.from(const ExpiredAtLaunch()),
      );

      expect(Uri.parse(location(router)).path, AppRoutes.signInPath);
      expect(
        Uri.parse(location(router)).queryParameters[AppRoutes.reasonQuery],
        AppRoutes.reasonExpired,
      );
      // The launch location, so signing in again opens the app's start.
      expect(
        Uri.parse(location(router)).queryParameters[AppRoutes.fromQuery],
        AppRoutes.homePath,
      );
      expect(
        find.textContaining(_en.signInExpiredBannerBody, findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('a damaged session counts as none: Sign in, no message', (
      tester,
    ) async {
      // What restoreSession gives for an unreadable token
      // (auth_repository_restore_session_test.dart).
      final router = await pumpApp(
        tester,
        AppLanguage.en,
        session: SessionAtLaunch.from(
          const SignedOutAtLaunch(onboardingSeen: true),
        ),
      );

      expect(location(router), AppRoutes.signInPath);
      expect(find.byType(SignInPage), findsOneWidget);
      expect(
        find.textContaining(_en.signInExpiredBannerBody, findRichText: true),
        findsNothing,
      );
    });
  });
}
