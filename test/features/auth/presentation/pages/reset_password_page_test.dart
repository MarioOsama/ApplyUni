import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/step_counter_l10n.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_ticker.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_api_harness.dart';
import '../../auth_bloc_setup.dart';
import '../../auth_fixtures.dart';
import '../../auth_samples.dart';
import 'auth_page_harness.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

/// New password (A.8, T033): the page test standard and US3's scenarios.
void main() {
  const email = 'student@example.com';
  const code = '481516';
  const password = 'Pa55 word!';
  late MockResetPasswordUseCase resetPassword;
  late MockGetConnectivityStatusUseCase getConnectivity;
  late MockConnectivityCubit connectivity;
  late PasswordRecoveryBloc bloc;
  late AuthBloc auth;
  late int done;
  late int rejected;
  late int backs;
  late int signIns;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const ResetPasswordParams(email: email, code: code, newPassword: 'x'),
    );
    registerFallbackValue(sampleSession);
  });

  setUp(() {
    resetPassword = MockResetPasswordUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => resetPassword(any()),
    ).thenAnswer((_) async => Right(PasswordResetAndSignedIn(sampleSession)));
    connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    done = rejected = backs = signIns = 0;
  });

  /// A.8 over a bloc whose code was just accepted.
  Future<void> pumpPage(
    WidgetTester tester,
    Locale locale, {
    ResetPasswordUseCase? reset,
    RecoveryMode mode = RecoveryMode.public,
    AuthState authState = const AuthState.unauthenticated(),
  }) async {
    final requestCode = MockRequestResetCodeUseCase();
    final verifyCode = MockVerifyResetCodeUseCase();
    when(
      () => requestCode(const RequestCodeParams(email: email)),
    ).thenAnswer((_) async => const Right(CodeSent()));
    when(
      () => verifyCode(const VerifyCodeParams(email: email, code: code)),
    ).thenAnswer((_) async => const Right(CodeAccepted()));
    bloc = PasswordRecoveryBloc(
      mode: mode,
      email: email,
      requestCode: requestCode,
      verifyCode: verifyCode,
      resetPassword: reset ?? resetPassword,
      getConnectivity: getConnectivity,
      ticker: FakeTicker(),
      now: () => DateTime.utc(2026, 10, 28, 12),
    )..add(const PasswordRecoveryEvent.emailSubmitted());
    addTearDown(bloc.close);
    await tester.pump();
    bloc.add(const PasswordRecoveryEvent.codeChanged(code));
    await tester.pump();
    await tester.pump();
    expect(bloc.state.step, RecoveryStep.newPassword);
    auth = testAuthBloc(authState);
    addTearDown(auth.close);
    await pumpAuthPage(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<ConnectivityCubit>.value(value: connectivity),
          BlocProvider<PasswordRecoveryBloc>.value(value: bloc),
        ],
        child: ResetPasswordPage(
          onDone: () => done++,
          onCodeRejected: () => rejected++,
          onBack: () => backs++,
          onSignIn: () => signIns++,
        ),
      ),
      locale: locale,
    );
  }

  Finder field(int index) => find.descendant(
    of: find.byType(AppPasswordField).at(index),
    matching: find.byType(TextField),
  );

  bool hasFocus(WidgetTester tester, int index) =>
      tester.widget<TextField>(field(index)).focusNode?.hasFocus ?? false;

  Finder banner(String text) =>
      find.descendant(of: find.byType(AppBanner), matching: find.text(text));

  /// The checklist's points under the new password, in order.
  List<bool> rulesMet(WidgetTester tester) => tester
      .widget<AppChecklist>(find.byType(AppChecklist).first)
      .items
      .map((item) => item.met)
      .toList();

  Future<void> fill(WidgetTester tester, String first, String second) async {
    await tester.enterText(field(0), first);
    await tester.enterText(field(1), second);
    await tester.pump();
  }

  Future<void> save(WidgetTester tester, AppLocalizations l10n) async {
    final button = find.widgetWithText(AppButton, l10n.resetSaveAndSignIn);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('ResetPasswordPage (${lang.languageCode})', () {
      testWidgets('PTS 1 and 4: no overflow at 360 × 640 × 1.3; with the '
          'keyboard up the focused field stays on screen, and "next" reaches '
          'the confirm field, which shares it with the button', (
        tester,
      ) async {
        await pumpPage(tester, lang);
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.resetNewPasswordTitle), findsOneWidget);
        expect(find.text(l10n.stepCounterLtr(3, 3)), findsOneWidget);
        expect(find.byType(AppPasswordField), findsNWidgets(2));

        setKeyboard(tester, open: true);
        await tester.tap(field(0));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // At this size the checklist and the confirm field leave the button
        // too far below the new password to share the 340 left by the
        // keyboard, so the field wins (revealAboveKeyboard), as on A.2.
        expectVisible(tester, field(0), reason: 'field 0');
        expectVisible(tester, find.byType(AppChecklist), reason: 'checklist');

        // "Next" reaches the confirm field, which fits with the button.
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        expect(hasFocus(tester, 1), isTrue);
        expect(tester.takeException(), isNull);
        expectVisible(tester, field(1), reason: 'field 1');
        expectVisible(
          tester,
          find.widgetWithText(AppButton, l10n.resetSaveAndSignIn),
        );
      });

      testWidgets('the checklist ticks each rule as it is met (US3 '
          'scenario 1)', (tester) async {
        await pumpPage(tester, lang);
        await tester.tap(field(0));
        await tester.pump();
        expect(rulesMet(tester), [false, false, false, false, false]);

        await tester.enterText(field(0), 'Pa5');
        await tester.pump();
        // Length, capital, small letter, number, symbol.
        expect(rulesMet(tester), [false, true, true, true, false]);

        await tester.enterText(field(0), password);
        await tester.pump();
        expect(rulesMet(tester), [true, true, true, true, true]);
      });

      testWidgets('the same password twice shows "Passwords match"; a '
          'different one shows the mismatch once left (US3 scenario 2)', (
        tester,
      ) async {
        await pumpPage(tester, lang);
        await fill(tester, password, password);
        expect(find.text(l10n.passwordsMatch), findsOneWidget);

        await tester.enterText(field(1), 'Pa55 word');
        await tester.pump();
        expect(find.text(l10n.passwordsMatch), findsNothing);
        expect(find.text(l10n.errorPasswordsDontMatch), findsNothing);
        // Leaving the confirmation shows the message.
        await tester.tap(field(0));
        await tester.pump();
        expect(find.text(l10n.errorPasswordsDontMatch), findsOneWidget);
      });

      testWidgets('a weak password or a mismatch: nothing is sent, the '
          'messages show, and the first field to fix takes focus (US3 '
          'scenario 3)', (tester) async {
        await pumpPage(tester, lang);
        await fill(tester, 'password', 'other');
        await save(tester, l10n);

        verifyNever(() => resetPassword(any()));
        expect(find.text(l10n.errorPasswordWeak), findsOneWidget);
        expect(find.text(l10n.errorPasswordsDontMatch), findsOneWidget);
        expect(hasFocus(tester, 0), isTrue);
      });

      testWidgets('PTS 4: "next" moves to the confirmation; "done" saves', (
        tester,
      ) async {
        await pumpPage(tester, lang);
        await tester.enterText(field(0), password);
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pump();
        expect(hasFocus(tester, 1), isTrue);

        await tester.enterText(field(1), password);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        verify(
          () => resetPassword(
            const ResetPasswordParams(
              email: email,
              code: code,
              newPassword: password,
            ),
          ),
        ).called(1);
      });

      testWidgets('PTS 2: while saving, the button spins, a second tap sends '
          'nothing and back is ignored', (tester) async {
        final reply = Completer<Either<Failure, ResetPasswordOutcome>>();
        when(() => resetPassword(any())).thenAnswer((_) => reply.future);
        await pumpPage(tester, lang);
        await fill(tester, password, password);

        // Not settled: the spinner turns until the reply.
        final button = find.byType(AppButton);
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pump();
        await tester.pump();
        expect(tester.widget<AppButton>(button).isLoading, isTrue);
        await tester.tap(button, warnIfMissed: false);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.pump();
        verify(() => resetPassword(any())).called(1);
        expect(backs, 0);
        final pop = tester.widget<PopScope<dynamic>>(
          find.byWidgetPredicate((w) => w is PopScope),
        );
        expect(pop.canPop, isFalse);

        // Released here, in the test's clock, so the bloc can close.
        reply.complete(const Left(Failure.unknown()));
        await tester.pump();
        expect(tester.widget<AppButton>(button).isLoading, isFalse);
      });

      testWidgets('PTS 2: a server error shows in the banner; the values '
          'stay', (tester) async {
        when(() => resetPassword(any())).thenAnswer(
          (_) async => const Left(Failure.server(statusCode: 500)),
        );
        await pumpPage(tester, lang);
        await fill(tester, password, password);
        await save(tester, l10n);

        expect(banner(l10n.errorServer), findsOneWidget);
        expect(tester.widget<TextField>(field(0)).controller?.text, password);
        expect(tester.widget<TextField>(field(1)).controller?.text, password);
        expect(done, 0);
      });

      testWidgets('PTS 2: offline shows the banner and the message, sends '
          'nothing', (tester) async {
        whenListen(
          connectivity,
          const Stream<ConnectivityState>.empty(),
          initialState: const ConnectivityState(
            status: ConnectivityStatus.offline,
          ),
        );
        await pumpPage(tester, lang);
        when(
          () => getConnectivity(any()),
        ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));
        await fill(tester, password, password);
        await save(tester, l10n);

        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(banner(l10n.errorNetwork), findsOneWidget);
        verifyNever(() => resetPassword(any()));
      });

      testWidgets('a password the server refuses is marked under the field, '
          'in our words (US3 scenario 6, FR-015)', (tester) async {
        const serverText = 'Passwords must have at least one digit.';
        when(() => resetPassword(any())).thenAnswer(
          (_) async => const Left(
            Failure.validation(
              fieldErrors: {
                'NewPassword': [serverText],
              },
            ),
          ),
        );
        await pumpPage(tester, lang);
        await fill(tester, password, password);
        await save(tester, l10n);

        expect(find.text(l10n.errorFieldRejected), findsOneWidget);
        expect(find.byType(AppBanner), findsNothing);
        expect(find.textContaining(serverText), findsNothing);
        expect(hasFocus(tester, 0), isTrue);
      });

      testWidgets('reset and signed in: the system may save the password, '
          'then A.9 opens', (tester) async {
        await pumpPage(tester, lang);
        tester.testTextInput.log.clear();
        await fill(tester, password, password);
        await save(tester, l10n);

        expect(done, 1);
        expect(
          tester.testTextInput.log.map((call) => call.method),
          contains('TextInput.finishAutofillContext'),
        );
        // AuthBloc waits for A.9's Continue (research R3).
        expect(auth.state, const AuthState.unauthenticated());
      });

      testWidgets('the code refused at reset: back to A.7', (tester) async {
        when(() => resetPassword(any())).thenAnswer(
          (_) async => const Right(ResetCodeRejected(CodeExpired())),
        );
        await pumpPage(tester, lang);
        await fill(tester, password, password);
        await save(tester, l10n);

        expect(rejected, 1);
        expect(bloc.state.error, RecoveryError.codeExpired);
        expect(done, 0);
      });

      testWidgets('reset but the sign-in failed: the flow is dropped, '
          'AuthBloc holds the email, then Sign in opens once (FR-019)', (
        tester,
      ) async {
        when(() => resetPassword(any())).thenAnswer(
          (_) async => const Right(PasswordResetButSignInFailed(email)),
        );
        await pumpPage(tester, lang);
        await fill(tester, password, password);
        await save(tester, l10n);

        expect(
          auth.state,
          const AuthState.unauthenticated(
            reason: UnauthReason.passwordReset,
            prefillEmail: email,
          ),
        );
        expect(signIns, 1);
        expect(bloc.state.requestedEmail, isNull);
        expect(bloc.state.newPassword.value, isEmpty);
      });

      testWidgets('back calls the route (FR-016)', (tester) async {
        await pumpPage(tester, lang);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.pump();
        expect(backs, 1);
      });

      testWidgets('PTS 3: labelled 48 × 48 controls, read top to bottom', (
        tester,
      ) async {
        await pumpPage(tester, lang);
        await fill(tester, password, password);

        await expectAccessibleTargets(tester);
        final order = [
          find.bySemanticsLabel(l10n.actionBack),
          find.text(l10n.resetNewPasswordTitle),
          field(0),
          field(1),
          find.text(l10n.passwordsMatch),
          find.byType(AppButton),
        ];
        for (var i = 1; i < order.length; i++) {
          expect(
            tester.getRect(order[i - 1]).top,
            lessThan(tester.getRect(order[i]).top),
            reason: 'item $i',
          );
        }
      });
    });
  }

  group('ResetPasswordPage with the captured reset replies', () {
    final l10n = AppLocalizationsEn();
    // Each reply through the real API stack and repository; a reset that
    // worked signs in with `login_success_200`.
    for (final (fixtures, outcome) in [
      (['reset_success_200', 'login_success_200'], 'done'),
      (['reset_success_200', 'login_wrong_password_400'], 'signIn'),
      (['reset_invalid_code_400'], 'rejected'),
      (['reset_expired_code_400'], 'rejected'),
      (['reset_weak_password_400'], 'field'),
      (['reset_validation_400'], 'banner'),
    ]) {
      testWidgets(fixtures.join(' + '), (tester) async {
        final api = AuthApiHarness()
          ..adapter.enqueueAll(fixtures.map(authFakeResponse));
        final local = MockAuthLocalDataSource();
        when(() => local.saveSession(any())).thenAnswer((_) async {});
        final preferences = MockAuthPreferencesRepository();
        when(preferences.leaveGuestMode).thenAnswer((_) async {});
        when(preferences.clearAttempts).thenAnswer((_) async {});
        final reset = ResetPasswordUseCase(
          AuthRepositoryImpl(
            remote: AuthRemoteDataSource(api.client),
            local: local,
            sessionExpiredNotifier: api.sessionExpired,
            logger: MockAppLogger(),
            now: () => DateTime.utc(2026, 10, 28),
          ),
          preferences,
        );
        await pumpPage(tester, authLocales.first, reset: reset);
        await fill(tester, password, password);
        await save(tester, l10n);

        expect(
          (done, signIns, rejected),
          switch (outcome) {
            'done' => (1, 0, 0),
            'signIn' => (0, 1, 0),
            'rejected' => (0, 0, 1),
            _ => (0, 0, 0),
          },
        );
        expect(
          find.text(l10n.errorFieldRejected),
          outcome == 'field' ? findsOneWidget : findsNothing,
        );
        expect(
          banner(l10n.errorServer),
          outcome == 'banner' ? findsOneWidget : findsNothing,
        );
        // The server's own words never show (FR-015).
        for (final words in ['Passwords must', 'field is required']) {
          expect(find.textContaining(words), findsNothing);
        }
      });
    }
  });

  group('own account (FR-027, T042)', () {
    const signedIn = AuthState.authenticated(student: sampleStudent);

    for (final lang in authLocales) {
      final l10n = _l10n(lang);
      testWidgets('${lang.languageCode}: reset and signed in: the route is '
          'told, and AuthBloc is not (the same student)', (tester) async {
        await pumpPage(
          tester,
          lang,
          mode: RecoveryMode.ownAccount,
          authState: signedIn,
        );
        expect(tester.takeException(), isNull);
        await fill(tester, password, password);
        await save(tester, l10n);

        expect((done, signIns), (1, 0));
        expect(auth.state, signedIn);
      });
    }

    testWidgets('reset but the sign-in failed: AuthBloc signs out with the '
        'note and the email, then the route opens Sign in once', (
      tester,
    ) async {
      when(() => resetPassword(any())).thenAnswer(
        (_) async => const Right(PasswordResetButSignInFailed(email)),
      );
      await pumpPage(
        tester,
        authLocales.first,
        mode: RecoveryMode.ownAccount,
        authState: signedIn,
      );
      await fill(tester, password, password);
      await save(tester, AppLocalizationsEn());

      expect(
        auth.state,
        const AuthState.unauthenticated(
          reason: UnauthReason.passwordReset,
          prefillEmail: email,
        ),
      );
      expect((done, signIns), (0, 1));
      expect(bloc.state.requestedEmail, isNull);
    });
  });
}
