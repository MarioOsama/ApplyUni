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
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/recovery_test_setup.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

/// Records the flow bloc each stand-in step reads.
final List<PasswordRecoveryBloc> _seen = [];

/// A later step until its page exists (T033, T034): it only reads the
/// flow's bloc, as the real page will.
class _StandInStep extends StatelessWidget {
  const _StandInStep(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    _seen.add(context.read<PasswordRecoveryBloc>());
    return Scaffold(body: Text(name));
  }
}

/// The later steps' routes, relative to `/forgot-password`.
List<RouteBase> _standInSteps() => [
  for (final path in [
    AppRoutes.forgotPasswordNewPath,
    AppRoutes.forgotPasswordDonePath,
  ])
    GoRoute(
      path: path.substring('${AppRoutes.forgotPasswordPath}/'.length),
      builder: (_, _) => _StandInStep(path),
    ),
];

void main() {
  const typed = 'Student@Example.com';
  final en = AppLocalizationsEn();
  late FakeRecovery recovery;
  late MockConnectivityCubit connectivity;

  setUp(() {
    _seen.clear();
    connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivity);
    addTearDown(() => sl.unregister<ConnectivityCubit>());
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
      final router = GoRouter(
        initialLocation: AppRoutes.signInPath,
        routes: [
          GoRoute(
            path: AppRoutes.signInPath,
            builder: (_, _) => const Scaffold(body: Text('sign in')),
          ),
          RecoveryRoutes.publicFlow(handoff: handoff, steps: _standInSteps()),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouterApp(router);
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
      expect(
        identical(
          tester
              .element(find.byType(VerifyOtpPage))
              .read<PasswordRecoveryBloc>(),
          bloc,
        ),
        isTrue,
      );
      expectNothingPersonal(router);

      unawaited(
        router.push(
          AppRoutes.withFrom(AppRoutes.forgotPasswordNewPath, from),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppRoutes.forgotPasswordNewPath), findsOneWidget);
      expectNothingPersonal(router);
      // A.8 → A.9 is a go, so back can't return to the steps.
      router.go(AppRoutes.withFrom(AppRoutes.forgotPasswordDonePath, from));
      await tester.pumpAndSettle();
      expect(find.text(AppRoutes.forgotPasswordDonePath), findsOneWidget);
      expectNothingPersonal(router);
      expect(location(router), '/forgot-password/done?from=%2Fsaved');

      expect(recovery.blocs, hasLength(1), reason: 'one bloc per run');
      expect(_seen, isNotEmpty);
      expect(_seen.every((seen) => identical(seen, bloc)), isTrue);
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

    testWidgets('a right code pushes the new-password step, keeping from', (
      tester,
    ) async {
      final router = await openCodeStep(tester);

      // Pasted: six digits at once.
      await tester.enterText(
        find.descendant(
          of: find.byType(AppOtpField),
          matching: find.byType(TextField),
        ),
        '481516',
      );
      await tester.pumpAndSettle();

      verify(
        () => recovery.verifyCode(
          const VerifyCodeParams(email: 'student@example.com', code: '481516'),
        ),
      ).called(1);
      // No page there until T033; the location is what this checks.
      expect(
        location(router),
        '/forgot-password/new-password?from=%2Fsaved',
      );
      expectNothingPersonal(router);
    });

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
