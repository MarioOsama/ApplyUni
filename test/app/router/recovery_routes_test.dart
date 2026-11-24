import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/recovery_email_handoff.dart';
import 'package:apply_uni_app/app/router/recovery_routes.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/password_reset_success_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/recovery_test_setup.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_saved.dart';
import '../../helpers/pump_app.dart';

void main() {
  const typed = 'Student@Example.com';
  const password = 'Pa55 word!';
  final en = AppLocalizationsEn();
  late FakeRecovery recovery;
  late MockConnectivityCubit connectivity;

  setUp(() {
    connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivity);
    registerFakeExplore();
    registerNoSaved();
    addTearDown(() => sl.unregister<ConnectivityCubit>());
    addTearDown(unregisterFakeExplore);
    addTearDown(unregisterNoSaved);
    registerFakeSignIn(sl);
    recovery = registerFakeRecovery(sl);
  });

  // The top route's location: go_router keeps a pushed route out of the
  // configuration's own uri.
  String location(GoRouter router) => router.state.uri.toString();

  // recovery-routing §4: only `from` travels; no extra, no email.
  void expectNothingPersonal(GoRouter router) {
    final config = router.routerDelegate.currentConfiguration;
    expect(config.extra, isNull, reason: location(router));
    expect(
      location(router).toLowerCase(),
      isNot(contains('example.com')),
      reason: location(router),
    );
  }

  group('the flow bloc', () {
    // The whole design rests on this (T023): every step reads one bloc,
    // with its state, until the flow is left.
    testWidgets('is one instance across every step, with its state', (
      tester,
    ) async {
      final handoff = RecoveryEmailHandoff();
      final auth = testAuthBloc(const AuthState.unauthenticated());
      addTearDown(auth.close);
      final router = GoRouter(
        initialLocation: AppRoutes.signInPath,
        routes: [
          GoRoute(
            path: AppRoutes.signInPath,
            builder: (_, _) => const Scaffold(body: Text('sign in')),
          ),
          RecoveryRoutes.publicFlow(handoff: handoff),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouterApp(
        router,
        wrap: (app) => BlocProvider<AuthBloc>.value(value: auth, child: app),
      );
      PasswordRecoveryBloc blocOf(Type page) =>
          tester.element(find.byType(page)).read<PasswordRecoveryBloc>();
      const from = '/saved';

      handoff.put(typed);
      unawaited(
        router.push(AppRoutes.withFrom(AppRoutes.forgotPasswordPath, from)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
      expectNothingPersonal(router);
      final bloc = recovery.blocs.single;
      expect(bloc.state.email.value, typed);
      bloc
        ..add(const PasswordRecoveryEvent.emailChanged('changed@example.com'))
        ..add(const PasswordRecoveryEvent.emailSubmitted());
      await tester.pumpAndSettle();

      // A sent code opens A.7, over the same bloc.
      expect(find.byType(VerifyOtpPage), findsOneWidget);
      expect(location(router), '/forgot-password/code?from=%2Fsaved');
      expect(identical(blocOf(VerifyOtpPage), bloc), isTrue);
      expectNothingPersonal(router);

      // A right code pushes A.8, over the same bloc.
      bloc.add(const PasswordRecoveryEvent.codeChanged('481516'));
      await tester.pumpAndSettle();
      expect(find.byType(ResetPasswordPage), findsOneWidget);
      expect(location(router), '/forgot-password/new-password?from=%2Fsaved');
      expect(identical(blocOf(ResetPasswordPage), bloc), isTrue);
      expectNothingPersonal(router);

      // A reset that signed in goes to A.9: a go, inside the same shell,
      // so the bloc and its session survive and back can't return to the
      // steps.
      bloc
        ..add(const PasswordRecoveryEvent.newPasswordChanged(password))
        ..add(const PasswordRecoveryEvent.confirmationChanged(password))
        ..add(const PasswordRecoveryEvent.newPasswordSubmitted());
      await tester.pumpAndSettle();
      expect(find.byType(PasswordResetSuccessPage), findsOneWidget);
      expect(location(router), '/forgot-password/done?from=%2Fsaved');
      expect(identical(blocOf(PasswordResetSuccessPage), bloc), isTrue);
      expect(find.byType(ResetPasswordPage), findsNothing);
      expect(find.byType(ForgotPasswordEmailPage), findsNothing);
      expect(router.canPop(), isFalse);
      expectNothingPersonal(router);

      expect(recovery.blocs, hasLength(1), reason: 'one bloc per run');
      expect(bloc.isClosed, isFalse);
      expect(bloc.state.email.value, 'changed@example.com');
    });

    testWidgets('closes when the flow leaves the stack', (tester) async {
      final router = GoRouter(
        initialLocation: AppRoutes.signInPath,
        routes: [
          GoRoute(
            path: AppRoutes.signInPath,
            builder: (_, _) => const Scaffold(body: Text('sign in')),
          ),
          RecoveryRoutes.publicFlow(handoff: RecoveryEmailHandoff()),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouterApp(router);
      unawaited(router.push(AppRoutes.forgotPasswordPath));
      await tester.pumpAndSettle();
      final bloc = recovery.blocs.single;

      await tester.tap(find.bySemanticsLabel(en.actionBack));
      await tester.pumpAndSettle();

      expect(find.text('sign in'), findsOneWidget);
      expect(bloc.isClosed, isTrue);
    });
  });

  group('in the app', () {
    late AuthBloc auth;

    Widget withSession(Widget app) =>
        BlocProvider<AuthBloc>.value(value: auth, child: app);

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

    Finder emailInput() => find.descendant(
      of: find.byType(AppTextField),
      matching: find.byType(TextField),
    );
    String fieldText(WidgetTester tester) =>
        tester.widget<TextField>(emailInput()).controller?.text ?? '';

    testWidgets('signed out: the email typed on Sign in arrives filled in, '
        'and a later visit starts empty', (tester) async {
      final router = createRouter(const AuthState.unauthenticated());
      await tester.pumpRouterApp(router, wrap: withSession);
      expect(find.byType(SignInPage), findsOneWidget);

      await tester.enterText(emailInput().first, typed);
      await tester.tap(find.text(en.signInForgotPassword));
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
      expect(location(router), AppRoutes.forgotPasswordPath);
      expect(fieldText(tester), typed);
      expectNothingPersonal(router);

      // Back to Sign in, then a link straight to the flow.
      await tester.tap(find.bySemanticsLabel(en.actionBack));
      await tester.pumpAndSettle();
      expect(find.byType(SignInPage), findsOneWidget);
      router.go(AppRoutes.forgotPasswordPath);
      await tester.pumpAndSettle();
      expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
      expect(fieldText(tester), isEmpty);
    });

    testWidgets('Sign in passes its return location along', (tester) async {
      final router = createRouter(const AuthState.unauthenticated());
      await tester.pumpRouterApp(router, wrap: withSession);
      router.go(AppRoutes.withFrom(AppRoutes.signInPath, '/saved'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(en.signInForgotPassword));
      await tester.pumpAndSettle();

      expect(location(router), '/forgot-password?from=%2Fsaved');
    });

    testWidgets('a guest reaches the flow (public)', (tester) async {
      final router = createRouter(const AuthState.guest());
      await tester.pumpRouterApp(router, wrap: withSession);

      router.go(AppRoutes.forgotPasswordPath);
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
      expect(location(router), AppRoutes.forgotPasswordPath);
    });

    testWidgets('a signed-in student is sent away (guard rule 3)', (
      tester,
    ) async {
      final router = createRouter(
        const AuthState.authenticated(student: sampleStudent),
      );
      await tester.pumpRouterApp(router, wrap: withSession);

      router.go(AppRoutes.forgotPasswordPath);
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordEmailPage), findsNothing);
      expect(location(router), AppRoutes.explorePath);
      expect(recovery.blocs, isEmpty);
    });

    testWidgets('opened from a link, "Remembered it? Sign in" opens Sign in '
        'and drops what was typed', (tester) async {
      final router = createRouter(const AuthState.unauthenticated());
      await tester.pumpRouterApp(router, wrap: withSession);
      router.go(AppRoutes.forgotPasswordPath);
      await tester.pumpAndSettle();
      await tester.enterText(emailInput(), typed);
      final bloc = recovery.blocs.single;

      await tester.ensureVisible(find.text(en.resetSignInLink));
      await tester.tap(find.text(en.resetSignInLink));
      await tester.pumpAndSettle();

      expect(find.byType(SignInPage), findsOneWidget);
      expect(location(router), AppRoutes.signInPath);
      expect(bloc.isClosed, isTrue);
      expect(bloc.state.email, const EmailInput.pure());
    });

    /// Opens A.6 with `from=/saved`, types [typed] and sends a code.
    Future<GoRouter> openCodeStep(WidgetTester tester) async {
      final router = createRouter(const AuthState.unauthenticated());
      await tester.pumpRouterApp(router, wrap: withSession);
      router.go(AppRoutes.withFrom(AppRoutes.forgotPasswordPath, '/saved'));
      await tester.pumpAndSettle();
      await tester.enterText(emailInput(), typed);
      await tester.tap(find.text(en.resetSendCode));
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('a sent code opens A.7, keeping from', (tester) async {
      final router = await openCodeStep(tester);

      expect(find.byType(VerifyOtpPage), findsOneWidget);
      expect(location(router), '/forgot-password/code?from=%2Fsaved');
      expectNothingPersonal(router);
    });

    testWidgets('a cold link to the code step lands on A.6, keeping from '
        '(FR-028)', (tester) async {
      final router = createRouter(const AuthState.unauthenticated());
      await tester.pumpRouterApp(router, wrap: withSession);

      router.go(
        AppRoutes.withFrom(AppRoutes.forgotPasswordCodePath, '/saved'),
      );
      await tester.pumpAndSettle();

      expect(find.byType(VerifyOtpPage), findsNothing);
      expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
      expect(location(router), '/forgot-password?from=%2Fsaved');
    });

    Finder otpInput() => find.descendant(
      of: find.byType(AppOtpField),
      matching: find.byType(TextField),
    );

    /// [openCodeStep], then a right code pasted: A.8 opens.
    Future<GoRouter> openNewPasswordStep(WidgetTester tester) async {
      final router = await openCodeStep(tester);
      await tester.enterText(otpInput(), '481516');
      await tester.pumpAndSettle();
      expect(find.byType(ResetPasswordPage), findsOneWidget);
      return router;
    }

    /// Types [password] in both fields of A.8 and saves.
    Future<void> savePassword(WidgetTester tester) async {
      final fields = find.descendant(
        of: find.byType(AppPasswordField),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), password);
      await tester.enterText(fields.at(1), password);
      final save = find.text(en.resetSaveAndSignIn);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
    }

    testWidgets('a right code pushes A.8, keeping from', (tester) async {
      final router = await openNewPasswordStep(tester);

      verify(
        () => recovery.verifyCode(
          const VerifyCodeParams(email: 'student@example.com', code: '481516'),
        ),
      ).called(1);
      expect(
        location(router),
        '/forgot-password/new-password?from=%2Fsaved',
      );
      expectNothingPersonal(router);
    });

    for (final path in [
      AppRoutes.forgotPasswordNewPath,
      AppRoutes.forgotPasswordDonePath,
    ]) {
      testWidgets('a cold link to $path lands on A.6, keeping from (FR-028)', (
        tester,
      ) async {
        final router = createRouter(const AuthState.unauthenticated());
        await tester.pumpRouterApp(router, wrap: withSession);

        router.go(AppRoutes.withFrom(path, '/saved'));
        await tester.pumpAndSettle();

        expect(find.byType(ResetPasswordPage), findsNothing);
        expect(find.byType(PasswordResetSuccessPage), findsNothing);
        expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
        expect(location(router), '/forgot-password?from=%2Fsaved');
      });
    }

    for (final (name, leave) in <(String, Future<void> Function(WidgetTester))>[
      (
        'Continue',
        (tester) => tester.tap(find.text(en.passwordUpdatedContinue)),
      ),
      ('system back', (tester) => tester.binding.handlePopRoute()),
    ]) {
      testWidgets('A.9: $name signs in and opens from; the reset screens '
          'leave the history (FR-018)', (tester) async {
        final router = await openNewPasswordStep(tester);
        await savePassword(tester);
        expect(find.byType(PasswordResetSuccessPage), findsOneWidget);
        // AuthBloc hears of it only now (research R3).
        expect(auth.state, const AuthState.unauthenticated());
        final bloc = recovery.blocs.single;

        await leave(tester);
        await tester.pumpAndSettle();

        expect(auth.state.isSignedIn, isTrue);
        expect(location(router), '/saved');
        expect(find.byType(PasswordResetSuccessPage), findsNothing);
        expect(bloc.isClosed, isTrue);
        expect(router.canPop(), isFalse);
      });
    }

    testWidgets('a code refused at reset returns to A.7 with its message and '
        'empty boxes (FR-014)', (tester) async {
      when(() => recovery.resetPassword(any())).thenAnswer(
        (_) async => const Right(ResetCodeRejected(CodeExpired())),
      );
      final router = await openNewPasswordStep(tester);

      await savePassword(tester);

      expect(find.byType(ResetPasswordPage), findsNothing);
      expect(find.byType(VerifyOtpPage), findsOneWidget);
      expect(find.text(en.resetCodeExpired), findsOneWidget);
      expect(tester.widget<AppOtpField>(find.byType(AppOtpField)).value, '');
      expect(location(router), '/forgot-password/code?from=%2Fsaved');
    });

    testWidgets('reset but the sign-in failed: Sign in opens with the email '
        'and the note (FR-019)', (tester) async {
      when(() => recovery.resetPassword(any())).thenAnswer(
        (_) async =>
            const Right(PasswordResetButSignInFailed('student@example.com')),
      );
      final router = await openNewPasswordStep(tester);
      final bloc = recovery.blocs.single;

      await savePassword(tester);

      expect(find.byType(SignInPage), findsOneWidget);
      expect(location(router), '/sign-in?from=%2Fsaved');
      expect(
        find.textContaining(en.signInPasswordUpdatedBanner, findRichText: true),
        findsOneWidget,
      );
      expect(fieldText(tester), 'student@example.com');
      expect(bloc.isClosed, isTrue);
      expectNothingPersonal(router);
    });

    // Back from A.8 lands on A.7 with empty boxes; a new code opens A.8
    // again (FR-016).
    for (final (name, goBack)
        in <(String, Future<void> Function(WidgetTester))>[
          (
            'the back control',
            (tester) => tester.tap(find.bySemanticsLabel(en.actionBack).last),
          ),
          ('system back', (tester) => tester.binding.handlePopRoute()),
          (
            'a navigator pop (the swipe)',
            (tester) async =>
                tester.state<NavigatorState>(find.byType(Navigator).last).pop(),
          ),
        ]) {
      testWidgets('A.8: $name goes back to A.7 with empty boxes', (
        tester,
      ) async {
        final router = await openNewPasswordStep(tester);

        await goBack(tester);
        await tester.pumpAndSettle();

        expect(find.byType(ResetPasswordPage), findsNothing);
        expect(find.byType(VerifyOtpPage), findsOneWidget);
        expect(tester.widget<AppOtpField>(find.byType(AppOtpField)).value, '');
        final bloc = recovery.blocs.single;
        expect(bloc.state.step, RecoveryStep.code);
        expect(bloc.state.acceptedCode, isNull);
        expect(location(router), '/forgot-password/code?from=%2Fsaved');

        await tester.enterText(otpInput(), '481516');
        await tester.pumpAndSettle();
        expect(find.byType(ResetPasswordPage), findsOneWidget);
      });
    }

    // Every way back tells the bloc, so "Send code" opens A.7 again (T029).
    for (final (name, goBack)
        in <(String, Future<void> Function(WidgetTester))>[
          (
            'the back control',
            (tester) => tester.tap(find.bySemanticsLabel(en.actionBack).last),
          ),
          ('system back', (tester) => tester.binding.handlePopRoute()),
          (
            // Where the iOS swipe ends: the navigator pops the route.
            'a navigator pop (the swipe)',
            (tester) async =>
                tester.state<NavigatorState>(find.byType(Navigator).last).pop(),
          ),
        ]) {
      testWidgets('$name goes back to A.6 with the email kept, and Send code '
          'opens A.7 again', (tester) async {
        final router = await openCodeStep(tester);
        expect(find.byType(VerifyOtpPage), findsOneWidget);

        await goBack(tester);
        await tester.pumpAndSettle();

        expect(find.byType(VerifyOtpPage), findsNothing);
        expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
        expect(fieldText(tester), typed);
        expect(recovery.blocs.single.state.step, RecoveryStep.email);

        await tester.tap(find.text(en.resetSendCode));
        await tester.pumpAndSettle();
        expect(find.byType(VerifyOtpPage), findsOneWidget);
        expect(location(router), '/forgot-password/code?from=%2Fsaved');
        // The countdown still runs, so the same email asked nothing new
        // (FR-010).
        verify(() => recovery.requestCode(any())).called(1);
      });
    }
  });
}
