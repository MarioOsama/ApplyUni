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
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/verify_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/verify_otp_page.dart';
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
import '../../auth_fixtures.dart';
import 'auth_page_harness.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

void main() {
  const email = 'student@example.com';
  final start = DateTime.utc(2026, 10, 28, 12);
  late MockRequestResetCodeUseCase requestCode;
  late MockVerifyResetCodeUseCase verifyCode;
  late MockGetConnectivityStatusUseCase getConnectivity;
  late MockConnectivityCubit connectivity;
  late FakeTicker ticker;
  late DateTime now;
  late PasswordRecoveryBloc bloc;
  late int accepted;
  late int backs;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RequestCodeParams(email: email));
    registerFallbackValue(
      const VerifyCodeParams(email: email, code: '000000'),
    );
  });

  setUp(() {
    requestCode = MockRequestResetCodeUseCase();
    verifyCode = MockVerifyResetCodeUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    ticker = FakeTicker();
    now = start;
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => requestCode(any()),
    ).thenAnswer((_) async => const Right(CodeSent()));
    when(
      () => verifyCode(any()),
    ).thenAnswer((_) async => const Right(CodeAccepted()));
    connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    accepted = backs = 0;
  });

  /// A.7 over a bloc that has just sent a code to [email], with its
  /// countdown running.
  Future<void> pumpPage(
    WidgetTester tester,
    Locale locale, {
    VerifyResetCodeUseCase? check,
    RecoveryMode mode = RecoveryMode.public,
  }) async {
    bloc = PasswordRecoveryBloc(
      mode: mode,
      email: email,
      requestCode: requestCode,
      verifyCode: check ?? verifyCode,
      resetPassword: MockResetPasswordUseCase(),
      getConnectivity: getConnectivity,
      ticker: ticker,
      now: () => now,
    )..add(const PasswordRecoveryEvent.emailSubmitted());
    addTearDown(bloc.close);
    // The code request answers at once; let the bloc reach the code step.
    await tester.pump();
    expect(bloc.state.step, RecoveryStep.code);
    clearInteractions(requestCode);
    await pumpAuthPage(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<ConnectivityCubit>.value(value: connectivity),
          BlocProvider<PasswordRecoveryBloc>.value(value: bloc),
        ],
        child: VerifyOtpPage(
          onCodeAccepted: () => accepted++,
          onBack: () => backs++,
        ),
      ),
      locale: locale,
    );
  }

  // A reply a test holds back would keep the bloc's handler waiting, and
  // its close() in the tear-down with it. Call it after the page is built:
  // tear-downs run last first.
  void releaseOnTearDown(Completer<Either<Failure, VerifyCodeOutcome>> c) =>
      addTearDown(() {
        if (!c.isCompleted) c.complete(const Right(CodeInvalid()));
      });

  final input = find.descendant(
    of: find.byType(AppOtpField),
    matching: find.byType(TextField),
  );

  String codeShown(WidgetTester tester) =>
      tester.widget<AppOtpField>(find.byType(AppOtpField)).value;

  bool codeHasFocus(WidgetTester tester) =>
      tester.widget<TextField>(input).focusNode?.hasFocus ?? false;

  /// Pastes [code]: the platform hands over every digit at once.
  Future<void> paste(WidgetTester tester, String code) async {
    await tester.enterText(input, code);
    await tester.pump();
  }

  Finder banner(String text) =>
      find.descendant(of: find.byType(AppBanner), matching: find.text(text));

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('VerifyOtpPage (${lang.languageCode})', () {
      testWidgets('PTS 1: no overflow at 360 × 640 × 1.3; with the keyboard '
          'up the boxes and the resend line stay on screen', (tester) async {
        await pumpPage(tester, lang);
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.resetCodeTitle), findsOneWidget);
        expect(find.text(l10n.stepCounterLtr(2, 3)), findsOneWidget);
        expect(find.text(l10n.resetCodeSpamHint), findsOneWidget);
        expect(
          find.textContaining(email, findRichText: true),
          findsOneWidget,
        );

        setKeyboard(tester, open: true);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expectVisible(tester, find.byType(AppOtpField));
        expect(
          find.textContaining('1:00'),
          findsOneWidget,
          reason: 'the resend line',
        );
        expectVisible(tester, find.textContaining('1:00'));
      });

      testWidgets('opens with the first box focused and "Resend in 1:00" '
          '(US2 scenario 1)', (tester) async {
        await pumpPage(tester, lang);
        expect(codeHasFocus(tester), isTrue);
        expect(codeShown(tester), isEmpty);
        expect(find.textContaining('1:00'), findsOneWidget);
        expect(find.byType(AppTextLink), findsNothing);
      });

      for (final pasted in ['481-516', '٤٨١٥١٦']) {
        testWidgets('pasting "$pasted" fills the boxes and checks once '
            '(FR-006, FR-007)', (tester) async {
          await pumpPage(tester, lang);
          await paste(tester, pasted);
          await tester.pumpAndSettle();

          verify(
            () => verifyCode(
              const VerifyCodeParams(email: email, code: '481516'),
            ),
          ).called(1);
          expect(accepted, 1);
        });
      }

      testWidgets('PTS 2: while checking, the boxes are locked with '
          '"Checking the code…", and back is ignored', (tester) async {
        final reply = Completer<Either<Failure, VerifyCodeOutcome>>();
        when(() => verifyCode(any())).thenAnswer((_) => reply.future);
        await pumpPage(tester, lang);
        releaseOnTearDown(reply);

        await paste(tester, '481516');
        await tester.pump();
        expect(find.text(l10n.resetCodeChecking), findsOneWidget);
        expect(find.text(l10n.resetCodeSpamHint), findsNothing);
        expect(
          tester.widget<AppOtpField>(find.byType(AppOtpField)).enabled,
          isFalse,
        );
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.pump();
        expect(backs, 0);
        final pop = tester.widget<PopScope<dynamic>>(
          find.byWidgetPredicate((w) => w is PopScope),
        );
        expect(pop.canPop, isFalse);
        expect(tester.takeException(), isNull);

        reply.complete(const Right(CodeAccepted()));
        await tester.pumpAndSettle();
        verify(() => verifyCode(any())).called(1);
        expect(accepted, 1);
      });

      for (final (outcome, message) in [
        (const CodeInvalid(), l10n.resetCodeWrong),
        (const CodeExpired(), l10n.resetCodeExpired),
        (const CodeAttemptsExceeded(), l10n.resetCodeTooMany),
      ]) {
        testWidgets('${outcome.runtimeType}: its message in the banner, the '
            'boxes cleared with the error border, focus back (FR-008)', (
          tester,
        ) async {
          when(() => verifyCode(any())).thenAnswer((_) async => Right(outcome));
          await pumpPage(tester, lang);

          await paste(tester, '481516');
          await tester.pumpAndSettle();

          expect(banner(message), findsOneWidget);
          expect(codeShown(tester), isEmpty);
          expect(
            tester.widget<AppOtpField>(find.byType(AppOtpField)).hasError,
            isTrue,
          );
          expect(codeHasFocus(tester), isTrue);
          expect(find.text(l10n.actionRetry), findsNothing);
          expect(accepted, 0);
        });
      }

      testWidgets('a limit (429): "Too many attempts", the code kept, and '
          'Retry checks it again', (tester) async {
        when(() => verifyCode(any())).thenAnswer(
          (_) async => const Left(Failure.server(statusCode: 429)),
        );
        await pumpPage(tester, lang);
        await paste(tester, '481516');
        await tester.pumpAndSettle();

        expect(banner(l10n.signInTooManyAttempts), findsOneWidget);
        expect(codeShown(tester), '481516');

        when(
          () => verifyCode(any()),
        ).thenAnswer((_) async => const Right(CodeAccepted()));
        await tester.ensureVisible(find.text(l10n.actionRetry));
        await tester.tap(find.text(l10n.actionRetry));
        await tester.pumpAndSettle();
        verify(() => verifyCode(any())).called(2);
        expect(accepted, 1);
      });

      testWidgets('PTS 2: offline shows the banner and the message, sends '
          'nothing, keeps the code', (tester) async {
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

        await paste(tester, '481516');
        await tester.pumpAndSettle();

        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(banner(l10n.errorNetwork), findsOneWidget);
        verifyNever(() => verifyCode(any()));
        expect(codeShown(tester), '481516');
        expect(find.text(l10n.actionRetry), findsOneWidget);
      });

      testWidgets('the countdown reads from the clock; at zero "Resend code" '
          'sends a new code, clears the boxes and confirms (FR-009)', (
        tester,
      ) async {
        await pumpPage(tester, lang);
        await tester.enterText(input, '4');
        await tester.pump();

        now = start.add(const Duration(seconds: 18));
        unawaited(ticker.tick());
        await tester.pump();
        await tester.pump();
        expect(find.textContaining('0:42'), findsOneWidget);

        now = start.add(const Duration(seconds: 60));
        unawaited(ticker.tick());
        await tester.pump();
        await tester.pump();
        expect(find.text(l10n.resetResendCode), findsOneWidget);

        await tester.ensureVisible(find.text(l10n.resetResendCode));
        await tester.tap(find.text(l10n.resetResendCode));
        await tester.pumpAndSettle();

        verify(
          () => requestCode(const RequestCodeParams(email: email)),
        ).called(1);
        expect(codeShown(tester), isEmpty);
        expect(find.text(l10n.resetNewCodeSent), findsOneWidget);
        expect(find.textContaining('1:00'), findsOneWidget);
      });

      testWidgets('back tells the flow, then calls the route (FR-010)', (
        tester,
      ) async {
        await pumpPage(tester, lang);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.pumpAndSettle();
        expect(backs, 1);
        expect(bloc.state.step, RecoveryStep.email);
        expect(bloc.state.requestedEmail, email);
      });

      testWidgets('PTS 3: labelled 48 × 48 controls, read top to bottom', (
        tester,
      ) async {
        await pumpPage(tester, lang);

        await expectAccessibleTargets(tester);
        expect(find.bySemanticsLabel(l10n.otpFieldLabel), findsOneWidget);
        final order = [
          find.bySemanticsLabel(l10n.actionBack),
          find.text(l10n.resetCodeTitle),
          find.byType(AppOtpField),
          find.text(l10n.resetCodeSpamHint),
          find.textContaining('1:00'),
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

  group('VerifyOtpPage with the captured verify replies', () {
    final l10n = AppLocalizationsEn();
    // Each reply through the real API stack and repository.
    for (final (fixture, message, kept) in [
      ('verify_success_200', null, true),
      ('verify_invalid_code_400', l10n.resetCodeWrong, false),
      ('verify_expired_code_400', l10n.resetCodeExpired, false),
      ('verify_too_many_attempts_400', l10n.resetCodeTooMany, false),
      ('verify_validation_400', l10n.errorServer, true),
    ]) {
      testWidgets(fixture, (tester) async {
        final api = AuthApiHarness()
          ..adapter.enqueue(authFakeResponse(fixture));
        final check = VerifyResetCodeUseCase(
          AuthRepositoryImpl(
            remote: AuthRemoteDataSource(api.client),
            local: MockAuthLocalDataSource(),
            sessionExpiredNotifier: api.sessionExpired,
            logger: MockAppLogger(),
            now: () => start,
          ),
        );
        await pumpPage(tester, authLocales.first, check: check);

        await paste(tester, '481516');
        await tester.pumpAndSettle();

        if (message == null) {
          expect(accepted, 1);
          expect(bloc.state.step, RecoveryStep.newPassword);
          expect(find.byType(AppBanner), findsNothing);
          return;
        }
        expect(accepted, 0);
        expect(banner(message), findsOneWidget);
        // A refusal clears the boxes and marks them; a reply that decided
        // nothing about the code keeps it for Retry.
        expect(codeShown(tester), kept ? '481516' : isEmpty);
        expect(
          tester.widget<AppOtpField>(find.byType(AppOtpField)).hasError,
          !kept,
        );
        expect(
          find.text(l10n.actionRetry),
          kept ? findsOneWidget : findsNothing,
        );
      });
    }
  });

  group('own account (FR-027, T042)', () {
    for (final lang in authLocales) {
      final l10n = _l10n(lang);
      testWidgets('${lang.languageCode}: the same step for the account '
          'email; a pasted code is checked and A.8 opens', (tester) async {
        await pumpPage(tester, lang, mode: RecoveryMode.ownAccount);
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.stepCounterLtr(2, 3)), findsOneWidget);
        expect(
          find.textContaining(email, findRichText: true),
          findsOneWidget,
        );

        await paste(tester, '481516');
        await tester.pumpAndSettle();
        verify(
          () => verifyCode(
            const VerifyCodeParams(email: email, code: '481516'),
          ),
        ).called(1);
        expect(accepted, 1);
      });
    }

    testWidgets('back calls the route, which pops to A.6', (tester) async {
      await pumpPage(tester, authLocales.first, mode: RecoveryMode.ownAccount);
      await tester.tap(find.bySemanticsLabel(AppLocalizationsEn().actionBack));
      await tester.pump();
      expect(backs, 1);
    });
  });
}
