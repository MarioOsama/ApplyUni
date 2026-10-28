import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/auth_screen_exit.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';

/// A screen that only says where it is.
Widget _screen(String name) => Scaffold(body: Text(name));

/// Leaving Sign in and Create account where the guard can't (T062–T065,
/// contracts/auth-routing.md, "Leaving an auth screen"): the real guard and
/// refresh over a small route table, with the auth screens under
/// [AuthScreenExit] as the app's routes put them.
void main() {
  late AuthBloc authBloc;
  late GoRouter router;

  Future<void> pumpRouter(
    WidgetTester tester, {
    required AuthState initial,
    required String initialLocation,
    bool returningStudent = true,
  }) async {
    final repository = quietAuthRepository();
    when(
      () => repository.isReturningStudent(any()),
    ).thenAnswer((_) async => returningStudent);
    authBloc = testAuthBloc(initial, repository: repository);
    addTearDown(authBloc.close);
    final refresh = AuthRefresh(authBloc);
    addTearDown(refresh.dispose);
    final guard = AuthGuard(
      authState: () => authBloc.state,
      onboarding: OnboardingStatus(seen: true),
      isDevFlavor: false,
    );
    router = GoRouter(
      initialLocation: initialLocation,
      refreshListenable: refresh,
      redirect: guard.redirect,
      routes: [
        for (final path in [
          AppRoutes.explorePath,
          AppRoutes.savedPath,
          AppRoutes.welcomePath,
          AppRoutes.accountCreatedPath,
        ])
          GoRoute(path: path, builder: (_, _) => _screen(path)),
        for (final path in [AppRoutes.signInPath, AppRoutes.signUpPath])
          GoRoute(
            path: path,
            builder: (_, _) => AuthScreenExit(child: _screen(path)),
          ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  String uri() => router.routerDelegate.currentConfiguration.uri.toString();

  Future<void> push(WidgetTester tester, String location) async {
    // Not awaited: it completes when the pushed screen pops.
    // ignore: unawaited_futures
    router.push(location);
    await tester.pumpAndSettle();
  }

  Future<void> add(WidgetTester tester, AuthEvent event) async {
    authBloc.add(event);
    await tester.pumpAndSettle();
  }

  void expectOnly(String location) {
    expect(uri(), location);
    expect(find.text(Uri.parse(location).path), findsOneWidget);
    expect(router.canPop(), isFalse, reason: 'nothing to go back to');
  }

  group('a guest signs in from a prompt', () {
    testWidgets('Sign in pushed over Saved → back on Saved, signed in '
        '(US8 #3)', (tester) async {
      await pumpRouter(
        tester,
        initial: const AuthState.guest(),
        initialLocation: AppRoutes.savedPath,
      );
      await push(tester, '/sign-in?from=%2Fsaved');
      expect(find.text(AppRoutes.signInPath), findsOneWidget);

      await add(tester, AuthEvent.signedIn(sampleSession));

      expectOnly(AppRoutes.savedPath);
    });

    testWidgets('a student whose expired session was someone else → '
        'Explore, not the return location (FR-028)', (tester) async {
      await pumpRouter(
        tester,
        initial: const AuthState.guest(),
        initialLocation: AppRoutes.savedPath,
        returningStudent: false,
      );
      await push(tester, '/sign-in?from=%2Fsaved');

      await add(tester, AuthEvent.signedIn(sampleSession));

      expectOnly(AppRoutes.explorePath);
    });

    testWidgets('a new account from a prompt → Account created, then the '
        'tab (rule 2 alone)', (tester) async {
      await pumpRouter(
        tester,
        initial: const AuthState.guest(),
        initialLocation: AppRoutes.savedPath,
      );
      await push(tester, '/sign-up?from=%2Fsaved');

      await add(tester, AuthEvent.accountCreated(sampleSession));
      expectOnly('/account-created?from=%2Fsaved');

      await add(tester, const AuthEvent.welcomeAcknowledged());
      expectOnly(AppRoutes.savedPath);
    });

    testWidgets('back from the pushed Sign in → the tab, still a guest '
        '(US8 #4)', (tester) async {
      await pumpRouter(
        tester,
        initial: const AuthState.guest(),
        initialLocation: AppRoutes.savedPath,
      );
      await push(tester, '/sign-in?from=%2Fsaved');

      router.pop();
      await tester.pumpAndSettle();

      expectOnly(AppRoutes.savedPath);
      expect(authBloc.state, const AuthState.guest());
    });
  });

  group('Continue as guest → Explore, with the auth screens gone (FR-030)', () {
    for (final (name, start, pushed) in [
      ('a root Sign in', AppRoutes.signInPath, null),
      ('a root Create account', AppRoutes.signUpPath, null),
      ('Sign in pushed over Welcome', AppRoutes.welcomePath, '/sign-in'),
      ('Create account pushed over Welcome', AppRoutes.welcomePath, '/sign-up'),
    ]) {
      testWidgets(name, (tester) async {
        await pumpRouter(
          tester,
          initial: const AuthState.unauthenticated(),
          initialLocation: start,
        );
        if (pushed != null) await push(tester, pushed);

        await add(tester, const AuthEvent.guestRequested());

        expectOnly(AppRoutes.explorePath);
      });
    }
  });

  testWidgets('a sign-in on a root Sign in is left to the guard: one '
      'transition to the return location', (tester) async {
    await pumpRouter(
      tester,
      initial: const AuthState.unauthenticated(),
      initialLocation: '/sign-in?from=%2Fsaved',
    );

    await add(tester, AuthEvent.signedIn(sampleSession));

    expectOnly(AppRoutes.savedPath);
  });
}
