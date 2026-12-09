import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/change_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/change_password_test_setup.dart';
import '../../features/auth/recovery_test_setup.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_profile.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_documents.dart';
import '../../helpers/pump_app.dart';

/// Change password's route (T040) and the Profile row that opens it
/// (T041).
void main() {
  const current = 'Old-pa55 word';
  const password = 'New-pa55 word!';
  final en = AppLocalizationsEn();
  late AuthBloc auth;
  late FakeRecovery recovery;

  setUp(() {
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivity);
    registerFakeExplore();
    registerNoDocuments();
    registerFakeProfile();
    addTearDown(() => sl.unregister<ConnectivityCubit>());
    addTearDown(unregisterFakeExplore);
    registerFakeSignIn(sl);
    registerFakeChangePassword(sl);
    recovery = registerFakeRecovery(sl);
  });

  // The router as bootstrap wires it, with the session guard.
  GoRouter createRouter(AuthState initial) {
    auth = testAuthBloc(initial);
    addTearDown(auth.close);
    final refresh = AuthRefresh(auth);
    addTearDown(refresh.dispose);
    final router = AppRouter.create(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
      guards: [
        AuthGuard(
          authState: () => auth.state,
          onboarding: OnboardingStatus(seen: true),
          isDevFlavor: false,
        ),
      ],
      refreshListenable: refresh,
    );
    addTearDown(router.dispose);
    return router;
  }

  Future<GoRouter> pumpRouter(WidgetTester tester, AuthState initial) async {
    final router = createRouter(initial);
    await tester.pumpRouterApp(
      router,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: auth, child: app),
    );
    return router;
  }

  String location(GoRouter router) => router.state.uri.toString();

  Finder row() => find.text(isolate(en.profileChangePassword));

  Finder field(int index) => find.descendant(
    of: find.byType(AppPasswordField).at(index),
    matching: find.byType(TextField),
  );

  Future<void> changeIt(WidgetTester tester) async {
    await tester.enterText(field(0), current);
    await tester.enterText(field(1), password);
    await tester.enterText(field(2), password);
    final button = find.byType(AppButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  group('signed in', () {
    const signedIn = AuthState.authenticated(student: sampleStudent);

    testWidgets('Profile → Change password covers the tab bar; a change '
        'returns to Profile with "Password updated", still signed in', (
      tester,
    ) async {
      final router = await pumpRouter(tester, signedIn);
      router.go(AppRoutes.profilePath);
      await tester.pumpAndSettle();
      await tester.tap(row());
      await tester.pumpAndSettle();

      expect(find.byType(ChangePasswordPage), findsOneWidget);
      expect(location(router), AppRoutes.changePasswordPath);
      // On the root navigator: the shell, tab bar included, is below.
      expect(find.byType(AppTabBar), findsNothing);
      expect(router.routerDelegate.currentConfiguration.extra, isNull);

      await changeIt(tester);
      expect(find.byType(ChangePasswordPage), findsNothing);
      expect(location(router), AppRoutes.profilePath);
      expect(find.text(en.passwordUpdatedSnackbar), findsOneWidget);
      expect(auth.state, signedIn);
    });

    testWidgets('back returns to Profile with no note', (tester) async {
      final router = await pumpRouter(tester, signedIn);
      router.go(AppRoutes.profilePath);
      await tester.pumpAndSettle();
      await tester.tap(row());
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel(en.actionBack));
      await tester.pumpAndSettle();
      expect(location(router), AppRoutes.profilePath);
      expect(find.text(en.passwordUpdatedSnackbar), findsNothing);
    });

    testWidgets('opened from a link with nothing below: a change goes to '
        'Profile with the note, and back goes to Profile', (tester) async {
      final router = await pumpRouter(tester, signedIn);
      router.go(AppRoutes.changePasswordPath);
      await tester.pumpAndSettle();
      expect(find.byType(ChangePasswordPage), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(en.actionBack));
      await tester.pumpAndSettle();
      expect(location(router), AppRoutes.profilePath);

      router.go(AppRoutes.changePasswordPath);
      await tester.pumpAndSettle();
      await changeIt(tester);
      expect(location(router), AppRoutes.profilePath);
      expect(find.text(en.passwordUpdatedSnackbar), findsOneWidget);
    });
  });

  group('own-account reset (FR-027, T042)', () {
    const signedIn = AuthState.authenticated(student: sampleStudent);

    testWidgets('"Forgot your current password?" opens A.6 for the account '
        'email, in own-account mode; back returns to Change password', (
      tester,
    ) async {
      final router = await pumpRouter(tester, signedIn);
      router.go(AppRoutes.profilePath);
      await tester.pumpAndSettle();
      await tester.tap(row());
      await tester.pumpAndSettle();
      final link = find.text(en.changePasswordForgotCurrent);
      await tester.ensureVisible(link);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
      expect(location(router), AppRoutes.changePasswordResetPath);
      final bloc = recovery.blocs.single;
      expect(bloc.state.mode, RecoveryMode.ownAccount);
      expect(bloc.state.email.value, sampleStudent.email);
      // recovery-routing §4: nothing personal travels.
      expect(router.routerDelegate.currentConfiguration.extra, isNull);
      expect(location(router), isNot(contains('example.com')));

      await tester.tap(find.bySemanticsLabel(en.actionBack));
      await tester.pumpAndSettle();
      expect(find.byType(ChangePasswordPage), findsOneWidget);
      expect(location(router), AppRoutes.changePasswordPath);
      expect(bloc.isClosed, isTrue);
    });

    testWidgets('a cold link to a later step lands on A.6 (FR-028)', (
      tester,
    ) async {
      final router = await pumpRouter(tester, signedIn);
      router.go(AppRoutes.changePasswordResetNewPath);
      await tester.pumpAndSettle();
      expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
      expect(location(router), AppRoutes.changePasswordResetPath);
    });
  });

  testWidgets('a guest has no row, and a link opens Sign in with the '
      'screen to return to (FR-020)', (tester) async {
    final router = await pumpRouter(tester, const AuthState.guest());
    router.go(AppRoutes.profilePath);
    await tester.pumpAndSettle();
    expect(row(), findsNothing);

    router.go(AppRoutes.changePasswordPath);
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
    expect(location(router), '/sign-in?from=%2Fprofile%2Fchange-password');
  });

  testWidgets('signed out, a link opens Sign in with the screen to return '
      'to', (tester) async {
    final router = await pumpRouter(tester, const AuthState.unauthenticated());
    router.go(AppRoutes.changePasswordPath);
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
    expect(location(router), '/sign-in?from=%2Fprofile%2Fchange-password');

    auth.add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();
    expect(find.byType(ChangePasswordPage), findsOneWidget);
  });
}
