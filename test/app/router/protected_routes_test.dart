import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';

/// An account-only route that exists only in this test (T049, T050).
const _accountOnlyPath = '/some/account-only';

/// A screen that only says where it is.
Widget _screen(String name) => Scaffold(body: Text(name));

void main() {
  late AuthBloc authBloc;
  late GoRouter router;

  /// The real guard over a small route table: the auth routes, Explore and
  /// [_accountOnlyPath]. The guard reads this router's table for the
  /// return location, as it reads the app's.
  Future<void> pumpRouter(
    WidgetTester tester, {
    AuthState initial = const AuthState.unauthenticated(),
    String initialLocation = AppRoutes.explorePath,
    bool onboardingSeen = false,
  }) async {
    authBloc = testAuthBloc(initial);
    addTearDown(authBloc.close);
    final refresh = AuthRefresh(authBloc);
    addTearDown(refresh.dispose);
    final guard = AuthGuard(
      authState: () => authBloc.state,
      // Not seen by default: even before Welcome, an account-only link goes
      // to Sign in.
      onboarding: OnboardingStatus(seen: onboardingSeen),
      isDevFlavor: false,
    );
    router = GoRouter(
      initialLocation: initialLocation,
      refreshListenable: refresh,
      redirect: guard.redirect,
      routes: [
        for (final path in [
          AppRoutes.explorePath,
          AppRoutes.signInPath,
          AppRoutes.signUpPath,
          AppRoutes.accountCreatedPath,
          _accountOnlyPath,
        ])
          GoRoute(path: path, builder: (_, _) => _screen(path)),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  String uri() => router.routerDelegate.currentConfiguration.uri.toString();

  Future<void> go(WidgetTester tester, String location) async {
    router.go(location);
    await tester.pumpAndSettle();
  }

  Future<void> signIn(WidgetTester tester) async {
    authBloc.add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();
  }

  testWidgets('signed out, an account-only link opens Sign in, and signing '
      'in opens it (SC-005)', (tester) async {
    await pumpRouter(tester);
    await go(tester, _accountOnlyPath);
    expect(uri(), '/sign-in?from=%2Fsome%2Faccount-only');
    expect(find.text(AppRoutes.signInPath), findsOneWidget);

    await signIn(tester);
    expect(uri(), _accountOnlyPath);
    expect(find.text(_accountOnlyPath), findsOneWidget);
  });

  testWidgets('the same at launch: a deep link the app opens with', (
    tester,
  ) async {
    await pumpRouter(tester, initialLocation: '$_accountOnlyPath?id=7');
    expect(uri(), '/sign-in?from=%2Fsome%2Faccount-only%3Fid%3D7');

    await signIn(tester);
    expect(uri(), '$_accountOnlyPath?id=7');
  });

  testWidgets('a guest-allowed screen opens Sign in with no return '
      'location, once Welcome was seen', (tester) async {
    await pumpRouter(tester, onboardingSeen: true);
    expect(uri(), AppRoutes.signInPath);
  });

  testWidgets('a return location with no route opens Explore (US4 #3)', (
    tester,
  ) async {
    await pumpRouter(tester);
    await go(tester, '/sign-in?from=%2Fno%2Fsuch%2Fscreen');
    await signIn(tester);
    expect(uri(), AppRoutes.explorePath);
  });

  for (final from in [
    'https://evil.example',
    '//evil.example/x',
    AppRoutes.signUpPath,
    AppRoutes.accountCreatedPath,
    AppRoutes.signInPath,
  ]) {
    testWidgets('from=$from is dropped, with no redirect loop', (
      tester,
    ) async {
      await pumpRouter(tester);
      await go(
        tester,
        Uri(
          path: AppRoutes.signInPath,
          queryParameters: {AppRoutes.fromQuery: from},
        ).toString(),
      );

      await signIn(tester);
      expect(uri(), AppRoutes.explorePath);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('an unknown account-only path keeps no return location', (
    tester,
  ) async {
    await pumpRouter(tester);
    await go(tester, '/no/such/screen');
    expect(uri(), AppRoutes.signInPath);
  });

  testWidgets('signed in, Sign in and Create account lead to Explore', (
    tester,
  ) async {
    await pumpRouter(
      tester,
      initial: const AuthState.authenticated(student: sampleStudent),
    );
    for (final path in [AppRoutes.signInPath, AppRoutes.signUpPath]) {
      await go(tester, path);
      expect(uri(), AppRoutes.explorePath, reason: path);
    }
    await go(tester, _accountOnlyPath);
    expect(uri(), _accountOnlyPath);
  });
}
