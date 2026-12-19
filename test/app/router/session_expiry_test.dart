import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../features/auth/sign_up_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_saved.dart';
import '../../helpers/pump_app.dart';

const _devPageText = 'dev page';

/// A stand-in for the dev routes: `/dev`, pushed by name as the real
/// "Dev tools" entry does.
DevRoutes _devRoutes() => DevRoutes(
  routes: [
    GoRoute(
      name: AppRoutes.devTools,
      path: AppRoutes.devToolsPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => const Center(child: Text(_devPageText)),
    ),
  ],
  tabSubRoutes: (_) => const [],
  entry: (_) => const SizedBox.shrink(),
);

/// The session ending while the app is in use (T054, US5).
void main() {
  final en = AppLocalizationsEn();
  final other = Session(
    token: 'other.token.sig',
    userId: '00000000-0000-0000-0000-000000000002',
    expiresAt: sampleExpiresAt,
    student: sampleStudent,
  );

  late MockAuthRepository repository;
  late StreamController<void> expiry;
  late AuthBloc authBloc;

  setUp(() {
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
    registerNoSaved();
    registerFakeSignIn(sl);
    registerFakeSignUp(sl);
    repository = quietAuthRepository();
  });

  tearDown(() async {
    await sl.unregister<ConnectivityCubit>();
    await unregisterFakeExplore();
    await unregisterNoSaved();
  });

  /// Pumps the app's router, signed in, with the session guard as
  /// bootstrap wires it.
  Future<GoRouter> pumpSignedIn(
    WidgetTester tester, {
    Flavor flavor = Flavor.prod,
  }) async {
    // In the test body, so the stream lives in the test's fake-async zone.
    expiry = StreamController<void>.broadcast();
    addTearDown(expiry.close);
    when(() => repository.sessionExpired).thenAnswer((_) => expiry.stream);
    authBloc = testAuthBloc(
      const AuthState.authenticated(student: sampleStudent),
      repository: repository,
    );
    addTearDown(authBloc.close);
    final refresh = AuthRefresh(authBloc);
    addTearDown(refresh.dispose);
    final router = AppRouter.create(
      flavor: flavor,
      errorReporter: const NoopErrorReporter(),
      guards: [
        AuthGuard(
          authState: () => authBloc.state,
          onboarding: OnboardingStatus(seen: true),
          isDevFlavor: flavor == Flavor.dev,
        ),
      ],
      refreshListenable: refresh,
      dev: flavor == Flavor.dev ? _devRoutes() : null,
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: authBloc, child: app),
    );
    return router;
  }

  String uri(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.toString();

  Finder banner() =>
      find.textContaining(en.signInExpiredBannerBody, findRichText: true);

  Future<void> expire(WidgetTester tester) async {
    expiry.add(null);
    await tester.pumpAndSettle();
  }

  Future<void> signInAs(
    WidgetTester tester,
    Session session, {
    required bool returning,
  }) async {
    when(
      () => repository.isReturningStudent(any()),
    ).thenAnswer((_) async => returning);
    authBloc.add(AuthEvent.signedIn(session));
    await tester.pumpAndSettle();
  }

  testWidgets('on Explore, an expiry opens Sign in as the root with the '
      'banner once', (tester) async {
    final router = await pumpSignedIn(tester);
    expect(uri(router), AppRoutes.explorePath);

    await expire(tester);
    expect(uri(router), '/sign-in?reason=expired&from=%2Fexplore');
    expect(find.byType(SignInPage), findsOneWidget);
    expect(banner(), findsOneWidget);
    expect(router.canPop(), isFalse);
    verify(repository.expireSession).called(1);

    // A second expiry signal (another late 401) changes nothing.
    await expire(tester);
    expect(banner(), findsOneWidget);
    verifyNever(repository.expireSession);
  });

  testWidgets('the same student signs back in → the screen they were on', (
    tester,
  ) async {
    final router = await pumpSignedIn(tester);
    router.go(AppRoutes.savedPath);
    await tester.pumpAndSettle();

    await expire(tester);
    expect(uri(router), '/sign-in?reason=expired&from=%2Fsaved');

    await signInAs(tester, sampleSession, returning: true);
    expect(uri(router), AppRoutes.savedPath);
  });

  testWidgets('another student signs in → Explore, not that screen', (
    tester,
  ) async {
    final router = await pumpSignedIn(tester);
    router.go(AppRoutes.savedPath);
    await tester.pumpAndSettle();
    await expire(tester);

    await signInAs(tester, other, returning: false);
    expect(uri(router), AppRoutes.explorePath);
  });

  testWidgets('a later Sign in opens without the banner', (tester) async {
    final router = await pumpSignedIn(tester);
    await expire(tester);
    expect(banner(), findsOneWidget);

    router.go(AppRoutes.signUpPath);
    await tester.pumpAndSettle();
    router.go(AppRoutes.signInPath);
    await tester.pumpAndSettle();
    expect(banner(), findsNothing);
  });

  testWidgets('on Dev tools (dev flavor), the expiry returns there after '
      'the same student signs back in', (tester) async {
    final router = await pumpSignedIn(tester, flavor: Flavor.dev);
    unawaited(router.pushNamed(AppRoutes.devTools));
    await tester.pumpAndSettle();
    expect(find.text(_devPageText), findsOneWidget);

    await expire(tester);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(banner(), findsOneWidget);
    expect(
      Uri.parse(uri(router)).queryParameters[AppRoutes.fromQuery],
      AppRoutes.devToolsPath,
    );

    await signInAs(tester, sampleSession, returning: true);
    expect(find.text(_devPageText), findsOneWidget);
  });
}
