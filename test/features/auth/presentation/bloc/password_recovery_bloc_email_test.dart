import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/otp_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_ticker.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

void main() {
  late MockRequestResetCodeUseCase requestCode;
  late MockGetConnectivityStatusUseCase getConnectivity;
  late FakeTicker ticker;
  // The clock the bloc reads; tests move it by hand, next to the ticks.
  late DateTime now;
  final start = DateTime.utc(2026, 10, 28, 12);
  const typed = '  Student@Example.com ';
  const normalized = 'student@example.com';

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RequestCodeParams(email: normalized));
  });

  setUp(() {
    requestCode = MockRequestResetCodeUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    ticker = FakeTicker();
    now = start;
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => requestCode(any()),
    ).thenAnswer((_) async => const Right(CodeSent()));
  });

  PasswordRecoveryBloc build({
    RecoveryMode mode = RecoveryMode.public,
    String? email,
  }) => PasswordRecoveryBloc(
    mode: mode,
    email: email,
    requestCode: requestCode,
    verifyCode: MockVerifyResetCodeUseCase(),
    resetPassword: MockResetPasswordUseCase(),
    getConnectivity: getConnectivity,
    ticker: ticker,
    now: () => now,
  );

  void replies(Either<Failure, RequestCodeOutcome> reply) =>
      when(() => requestCode(any())).thenAnswer((_) async => reply);

  // The state after a code was sent to [normalized] at [start].
  PasswordRecoveryState codeStep(Duration wait) => PasswordRecoveryState(
    step: RecoveryStep.code,
    email: const EmailInput.dirty(typed),
    requestedEmail: normalized,
    resendAt: start.add(wait),
    resendRemaining: wait,
    touched: const {RecoveryField.email},
  );

  const filled = PasswordRecoveryState(
    email: EmailInput.dirty(typed),
    touched: {RecoveryField.email},
  );
  final sending = filled.copyWith(status: FormzSubmissionStatus.inProgress);

  group('start', () {
    test('fills in the email it is given, untouched', () {
      final bloc = build(email: typed);
      addTearDown(bloc.close);
      expect(bloc.state.mode, RecoveryMode.public);
      expect(bloc.state.step, RecoveryStep.email);
      expect(bloc.state.email, const EmailInput.dirty(typed));
      expect(bloc.state.emailError, isNull);
    });

    test('starts empty without an email, or with an empty one', () {
      for (final email in [null, '']) {
        final bloc = build(email: email);
        addTearDown(bloc.close);
        expect(bloc.state, const PasswordRecoveryState());
      }
    });

    test("keeps the own-account mode, with the account's email fixed", () {
      final bloc = build(mode: RecoveryMode.ownAccount, email: normalized);
      addTearDown(bloc.close);
      expect(bloc.state.mode, RecoveryMode.ownAccount);
      expect(bloc.state.emailFixed, isTrue);
    });

    test('an own account without an email, and the public flow, leave the '
        'email free', () {
      for (final bloc in [
        build(mode: RecoveryMode.ownAccount, email: ''),
        build(mode: RecoveryMode.ownAccount),
        build(email: normalized),
      ]) {
        addTearDown(bloc.close);
        expect(bloc.state.emailFixed, isFalse);
      }
    });
  });

  group('EmailChanged', () {
    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'records the email and drops an earlier error',
      build: build,
      seed: () => const PasswordRecoveryState(
        status: FormzSubmissionStatus.failure,
        error: RecoveryError.server,
      ),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.emailChanged('a@b')),
      expect: () => [
        const PasswordRecoveryState(
          email: EmailInput.dirty('a@b'),
          status: FormzSubmissionStatus.failure,
        ),
      ],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      "can't change the signed-in student's own email (FR-027)",
      build: () => build(mode: RecoveryMode.ownAccount, email: normalized),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.emailChanged('x')),
      expect: () => <PasswordRecoveryState>[],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'an own account without an email types one (Maro, 2026-10-29)',
      build: () => build(mode: RecoveryMode.ownAccount, email: ''),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.emailChanged('a@b')),
      expect: () => [
        const PasswordRecoveryState(
          mode: RecoveryMode.ownAccount,
          email: EmailInput.dirty('a@b'),
        ),
      ],
    );

    test('an edit while a request runs is kept; the request keeps the email '
        'it sent', () async {
      final reply = Completer<Either<Failure, RequestCodeOutcome>>();
      when(() => requestCode(any())).thenAnswer((_) => reply.future);
      final bloc = build(email: typed)
        ..add(const PasswordRecoveryEvent.emailSubmitted());
      addTearDown(bloc.close);
      await pumpEventQueue();

      bloc.add(const PasswordRecoveryEvent.emailChanged('other@example.com'));
      await pumpEventQueue();
      expect(bloc.state.email.value, 'other@example.com');
      reply.complete(const Right(CodeSent()));
      await pumpEventQueue();

      verify(
        () => requestCode(const RequestCodeParams(email: normalized)),
      ).called(1);
      expect(bloc.state.requestedEmail, normalized);
    });
  });

  blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
    'FieldLeft marks the field touched once',
    build: build,
    act: (bloc) => bloc
      ..add(const PasswordRecoveryEvent.fieldLeft(RecoveryField.email))
      ..add(const PasswordRecoveryEvent.fieldLeft(RecoveryField.email)),
    expect: () => [
      const PasswordRecoveryState(touched: {RecoveryField.email}),
    ],
  );

  group('EmailSubmitted', () {
    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'an invalid email shows its message and sends nothing',
      build: () => build(email: 'student@'),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.emailSubmitted()),
      expect: () => [
        const PasswordRecoveryState(
          email: EmailInput.dirty('student@'),
          touched: {RecoveryField.email},
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.emailError, EmailInputError.invalid);
        verifyNever(() => getConnectivity(any()));
        verifyNever(() => requestCode(any()));
      },
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'an empty email shows its message and sends nothing',
      build: build,
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.emailSubmitted()),
      verify: (bloc) {
        expect(bloc.state.emailError, EmailInputError.empty);
        verifyNever(() => requestCode(any()));
      },
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'offline shows the offline error and sends nothing',
      build: () => build(email: typed),
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline)),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.emailSubmitted()),
      expect: () => [
        filled,
        filled.copyWith(
          status: FormzSubmissionStatus.failure,
          error: RecoveryError.offline,
        ),
      ],
      verify: (_) => verifyNever(() => requestCode(any())),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'an unreadable connectivity status lets the request decide',
      build: () => build(email: typed),
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown())),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.emailSubmitted()),
      verify: (_) => verify(() => requestCode(any())).called(1),
    );

    for (final (name, outcome) in [
      ('CodeSent', const CodeSent()),
      ('CodeSentUnconfirmed', const CodeSentUnconfirmed()),
    ]) {
      blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
        '$name: on to the code step, with a 60 s countdown',
        build: () => build(email: typed),
        setUp: () => replies(Right(outcome)),
        act: (bloc) => bloc.add(const PasswordRecoveryEvent.emailSubmitted()),
        expect: () => [
          filled,
          sending,
          codeStep(const Duration(seconds: 60)),
        ],
        verify: (_) {
          // Sent trimmed and lower-cased.
          verify(
            () => requestCode(const RequestCodeParams(email: normalized)),
          ).called(1);
          // blocTest has closed the bloc by now; 'close stops the ticker'
          // checks the listener while it runs.
          expect(ticker.intervals, [const Duration(seconds: 1)]);
        },
      );
    }

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'a new code clears one typed for an earlier code',
      build: () => build(email: typed),
      seed: () => filled.copyWith(code: const OtpInput.dirty('123')),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.emailSubmitted()),
      verify: (bloc) => expect(bloc.state.code, const OtpInput.pure()),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      "ResendTooSoon: on to the code step with the server's wait, no message",
      build: () => build(email: typed),
      setUp: () => replies(const Right(ResendTooSoon(42))),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.emailSubmitted()),
      expect: () => [
        filled,
        sending,
        codeStep(const Duration(seconds: 42)),
      ],
    );

    for (final (name, failure, error) in [
      (
        '429',
        const Failure.server(statusCode: 429),
        RecoveryError.tooManyAttempts,
      ),
      ('500', const Failure.server(statusCode: 500), RecoveryError.server),
      (
        'validation',
        const Failure.validation(fieldErrors: {}),
        RecoveryError.server,
      ),
      ('unauthorized', const Failure.unauthorized(), RecoveryError.server),
      ('network', const Failure.network(), RecoveryError.offline),
      ('timeout', const Failure.timeout(), RecoveryError.timeout),
      ('cache', const Failure.cache(), RecoveryError.unknown),
      ('unknown', const Failure.unknown(), RecoveryError.unknown),
    ]) {
      blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
        'a $name failure stays on the email step with its error',
        build: () => build(email: typed),
        setUp: () => replies(Left(failure)),
        act: (bloc) => bloc.add(const PasswordRecoveryEvent.emailSubmitted()),
        expect: () => [
          filled,
          sending,
          filled.copyWith(
            status: FormzSubmissionStatus.failure,
            error: error,
          ),
        ],
        verify: (_) => expect(ticker.intervals, isEmpty),
      );
    }

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'the same email inside the countdown goes to the code step, sending '
      'nothing (FR-010)',
      build: build,
      seed: () => codeStep(
        const Duration(seconds: 60),
      ).copyWith(step: RecoveryStep.email),
      act: (bloc) {
        now = start.add(const Duration(seconds: 20));
        bloc.add(const PasswordRecoveryEvent.emailSubmitted());
      },
      expect: () => [codeStep(const Duration(seconds: 60))],
      verify: (_) {
        verifyNever(() => getConnectivity(any()));
        verifyNever(() => requestCode(any()));
      },
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'the same email after the countdown sends a new code',
      build: build,
      seed: () => codeStep(
        const Duration(seconds: 60),
      ).copyWith(step: RecoveryStep.email, resendRemaining: null),
      act: (bloc) {
        now = start.add(const Duration(seconds: 60));
        bloc.add(const PasswordRecoveryEvent.emailSubmitted());
      },
      verify: (bloc) {
        verify(() => requestCode(any())).called(1);
        expect(
          bloc.state.resendAt,
          start.add(const Duration(seconds: 120)),
        );
      },
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'a different email inside the countdown sends, and restarts it',
      build: build,
      seed: () => codeStep(const Duration(seconds: 60)).copyWith(
        step: RecoveryStep.email,
        email: const EmailInput.dirty('other@example.com'),
      ),
      act: (bloc) {
        now = start.add(const Duration(seconds: 20));
        bloc.add(const PasswordRecoveryEvent.emailSubmitted());
      },
      verify: (bloc) {
        verify(
          () =>
              requestCode(const RequestCodeParams(email: 'other@example.com')),
        ).called(1);
        expect(bloc.state.requestedEmail, 'other@example.com');
        expect(bloc.state.resendAt, start.add(const Duration(seconds: 80)));
      },
    );

    test('ten submits in a row send one request (SC-003)', () async {
      final reply = Completer<Either<Failure, RequestCodeOutcome>>();
      when(() => requestCode(any())).thenAnswer((_) => reply.future);
      final bloc = build(email: typed);
      addTearDown(bloc.close);

      for (var i = 0; i < 10; i++) {
        bloc.add(const PasswordRecoveryEvent.emailSubmitted());
      }
      await pumpEventQueue();
      expect(bloc.state.isBusy, isTrue);
      // And while it runs, more taps send nothing either.
      bloc.add(const PasswordRecoveryEvent.emailSubmitted());
      await pumpEventQueue();
      reply.complete(const Right(CodeSent()));
      await pumpEventQueue();

      verify(() => requestCode(any())).called(1);
      expect(bloc.state.step, RecoveryStep.code);
    });
  });

  group('countdown', () {
    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'each tick reads what is left from the clock',
      build: () => build(email: typed),
      act: (bloc) async {
        bloc.add(const PasswordRecoveryEvent.emailSubmitted());
        await pumpEventQueue();
        now = start.add(const Duration(seconds: 1));
        await ticker.tick();
        // Time in the background counts: a jump shows on the next tick.
        now = start.add(const Duration(seconds: 45));
        await ticker.tick();
      },
      skip: 3,
      expect: () => [
        codeStep(
          const Duration(seconds: 60),
        ).copyWith(resendRemaining: const Duration(seconds: 59)),
        codeStep(
          const Duration(seconds: 60),
        ).copyWith(resendRemaining: const Duration(seconds: 15)),
      ],
    );

    test('stops its ticker when the time is up', () async {
      final bloc = build(email: typed)
        ..add(const PasswordRecoveryEvent.emailSubmitted());
      addTearDown(bloc.close);
      await pumpEventQueue();
      expect(ticker.activeListeners, 1);

      now = start.add(const Duration(seconds: 61));
      await ticker.tick();
      await pumpEventQueue();

      expect(bloc.state.resendRemaining, isNull);
      expect(bloc.state.resendAt, start.add(const Duration(seconds: 60)));
      expect(ticker.activeListeners, 0);
      expect(ticker.cancelCount, 1);
    });
  });

  group('leaving the flow', () {
    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'FlowExited drops everything but the mode and stops the ticker',
      build: () => build(mode: RecoveryMode.ownAccount, email: typed),
      act: (bloc) async {
        bloc.add(const PasswordRecoveryEvent.emailSubmitted());
        await pumpEventQueue();
        bloc.add(const PasswordRecoveryEvent.flowExited());
      },
      skip: 3,
      expect: () => [
        const PasswordRecoveryState(mode: RecoveryMode.ownAccount),
      ],
      verify: (_) => expect(ticker.activeListeners, 0),
    );

    test('FlowExited also drops the code, passwords and session', () async {
      final bloc = build()
        ..emit(
          PasswordRecoveryState(
            step: RecoveryStep.done,
            email: const EmailInput.dirty(normalized),
            requestedEmail: normalized,
            code: const OtpInput.dirty('481516'),
            acceptedCode: '481516',
            session: sampleSession,
          ),
        );
      addTearDown(bloc.close);
      bloc.add(const PasswordRecoveryEvent.flowExited());
      await pumpEventQueue();
      expect(bloc.state, const PasswordRecoveryState());
    });

    test('close stops the ticker', () async {
      final bloc = build(email: typed)
        ..add(const PasswordRecoveryEvent.emailSubmitted());
      await pumpEventQueue();
      expect(ticker.activeListeners, 1);
      await bloc.close();
      expect(ticker.activeListeners, 0);
    });
  });

  group('toString holds no personal data (FR-032)', () {
    test('state', () {
      final text = PasswordRecoveryState(
        email: const EmailInput.dirty(normalized),
        requestedEmail: normalized,
        code: const OtpInput.dirty('481516'),
        acceptedCode: '481516',
        session: sampleSession,
      ).toString();
      expect(text, isNot(contains(normalized)));
      expect(text, isNot(contains('481516')));
      expect(text, isNot(contains(sampleSession.token)));
    });

    test('events', () {
      for (final event in const [
        PasswordRecoveryEvent.emailChanged(normalized),
        PasswordRecoveryEvent.codeChanged('481516'),
        PasswordRecoveryEvent.newPasswordChanged('Pa55word!'),
        PasswordRecoveryEvent.confirmationChanged('Pa55word!'),
      ]) {
        final text = event.toString();
        for (final secret in [normalized, '481516', 'Pa55word!']) {
          expect(text, isNot(contains(secret)), reason: text);
        }
      }
      expect(
        const PasswordRecoveryEvent.fieldLeft(RecoveryField.email).toString(),
        contains('RecoveryField.email'),
      );
    });
  });
}
