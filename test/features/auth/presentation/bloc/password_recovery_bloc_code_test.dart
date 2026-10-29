import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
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

void main() {
  late MockRequestResetCodeUseCase requestCode;
  late MockVerifyResetCodeUseCase verifyCode;
  late MockGetConnectivityStatusUseCase getConnectivity;
  late FakeTicker ticker;
  // The clock the bloc reads; tests move it by hand, next to the ticks.
  late DateTime now;
  final start = DateTime.utc(2026, 10, 28, 12);
  const email = 'student@example.com';
  const code = '481516';

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RequestCodeParams(email: email));
    registerFallbackValue(const VerifyCodeParams(email: email, code: code));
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
  });

  PasswordRecoveryBloc build() => PasswordRecoveryBloc(
    mode: RecoveryMode.public,
    requestCode: requestCode,
    verifyCode: verifyCode,
    resetPassword: MockResetPasswordUseCase(),
    getConnectivity: getConnectivity,
    ticker: ticker,
    now: () => now,
  );

  void verifies(Either<Failure, VerifyCodeOutcome> reply) =>
      when(() => verifyCode(any())).thenAnswer((_) async => reply);

  // The code step 18 s after a code was sent to [email] at [start]: the
  // countdown has 42 s left.
  final onCode = PasswordRecoveryState(
    step: RecoveryStep.code,
    email: const EmailInput.dirty(email),
    requestedEmail: email,
    resendAt: start.add(const Duration(seconds: 42)),
    resendRemaining: const Duration(seconds: 42),
    touched: const {RecoveryField.email},
  );
  final typed = onCode.copyWith(code: const OtpInput.dirty(code));
  final checking = typed.copyWith(status: FormzSubmissionStatus.inProgress);
  // The countdown is over: resend is open.
  final resendOpen = onCode.copyWith(
    resendAt: start.subtract(const Duration(seconds: 1)),
    resendRemaining: null,
  );

  group('CodeChanged', () {
    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'records the digits and drops the last message',
      build: build,
      seed: () => onCode.copyWith(
        status: FormzSubmissionStatus.failure,
        error: RecoveryError.codeInvalid,
        notice: RecoveryNotice.newCodeSent,
      ),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.codeChanged('48')),
      expect: () => [onCode.copyWith(code: const OtpInput.dirty('48'))],
      verify: (_) => verifyNever(() => verifyCode(any())),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'the sixth digit checks the code at once (FR-007)',
      build: build,
      seed: () => onCode,
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.codeChanged(code)),
      expect: () => [
        typed,
        checking,
        typed.copyWith(step: RecoveryStep.newPassword, acceptedCode: code),
      ],
      verify: (_) => verify(
        () => verifyCode(const VerifyCodeParams(email: email, code: code)),
      ).called(1),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'Arabic-Indic digits are checked as Western ones',
      build: build,
      seed: () => onCode,
      act: (bloc) =>
          bloc.add(const PasswordRecoveryEvent.codeChanged('٤٨١٥١٦')),
      verify: (bloc) {
        verify(
          () => verifyCode(const VerifyCodeParams(email: email, code: code)),
        ).called(1);
        expect(bloc.state.acceptedCode, code);
      },
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'is ignored on another step',
      build: build,
      seed: () => onCode.copyWith(step: RecoveryStep.email),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.codeChanged(code)),
      expect: () => <PasswordRecoveryState>[],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'is ignored while a check runs: the boxes are locked',
      build: build,
      seed: () => checking,
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.codeChanged('4')),
      expect: () => <PasswordRecoveryState>[],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'the same value again changes nothing',
      build: build,
      seed: () => onCode.copyWith(code: const OtpInput.dirty('48')),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.codeChanged('48')),
      expect: () => <PasswordRecoveryState>[],
    );
  });

  group('CodeSubmitted', () {
    for (final (outcome, error) in [
      (const CodeInvalid(), RecoveryError.codeInvalid),
      (const CodeExpired(), RecoveryError.codeExpired),
      (const CodeAttemptsExceeded(), RecoveryError.codeAttemptsExceeded),
    ]) {
      blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
        '${outcome.runtimeType}: its message, and the boxes clear (FR-008)',
        build: build,
        setUp: () => verifies(Right(outcome)),
        seed: () => typed,
        act: (bloc) => bloc.add(const PasswordRecoveryEvent.codeSubmitted()),
        expect: () => [
          checking,
          onCode.copyWith(status: FormzSubmissionStatus.failure, error: error),
        ],
      );
    }

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'offline: the offline error, the code kept, nothing sent',
      build: build,
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline)),
      seed: () => typed,
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.codeSubmitted()),
      expect: () => [
        typed.copyWith(
          status: FormzSubmissionStatus.failure,
          error: RecoveryError.offline,
        ),
      ],
      verify: (_) => verifyNever(() => verifyCode(any())),
    );

    for (final (failure, error) in [
      (
        const Failure.server(statusCode: 429),
        RecoveryError.tooManyAttempts,
      ),
      (const Failure.timeout(), RecoveryError.timeout),
      (const Failure.network(), RecoveryError.offline),
      (
        const Failure.server(statusCode: 500),
        RecoveryError.server,
      ),
      (const Failure.unknown(), RecoveryError.unknown),
    ]) {
      blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
        '${failure.runtimeType}: ${error.name}, the code kept for Retry',
        build: build,
        setUp: () => verifies(Left(failure)),
        seed: () => typed,
        act: (bloc) => bloc.add(const PasswordRecoveryEvent.codeSubmitted()),
        expect: () => [
          checking,
          typed.copyWith(status: FormzSubmissionStatus.failure, error: error),
        ],
      );
    }

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'Retry after a failure checks the same code again',
      build: build,
      seed: () => typed.copyWith(
        status: FormzSubmissionStatus.failure,
        error: RecoveryError.offline,
      ),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.codeSubmitted()),
      verify: (bloc) {
        verify(
          () => verifyCode(const VerifyCodeParams(email: email, code: code)),
        ).called(1);
        expect(bloc.state.step, RecoveryStep.newPassword);
      },
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'an incomplete code sends nothing',
      build: build,
      seed: () => onCode.copyWith(code: const OtpInput.dirty('48151')),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.codeSubmitted()),
      expect: () => <PasswordRecoveryState>[],
      verify: (_) => verifyNever(() => verifyCode(any())),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'sends nothing without a requested email',
      build: build,
      seed: () => typed.copyWith(requestedEmail: null),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.codeSubmitted()),
      expect: () => <PasswordRecoveryState>[],
    );

    test('ten checks in a row send one request (SC-003)', () async {
      final reply = Completer<Either<Failure, VerifyCodeOutcome>>();
      when(() => verifyCode(any())).thenAnswer((_) => reply.future);
      final bloc = build()..emit(typed);
      addTearDown(bloc.close);

      for (var i = 0; i < 10; i++) {
        bloc.add(const PasswordRecoveryEvent.codeSubmitted());
      }
      await pumpEventQueue();
      reply.complete(const Right(CodeInvalid()));
      await pumpEventQueue();

      verify(() => verifyCode(any())).called(1);
    });
  });

  group('ResendRequested', () {
    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'is ignored while the countdown runs (FR-009)',
      build: build,
      seed: () => onCode,
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.resendRequested()),
      expect: () => <PasswordRecoveryState>[],
      verify: (_) => verifyNever(() => requestCode(any())),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'is ignored while a request runs',
      build: build,
      seed: () => resendOpen.copyWith(status: FormzSubmissionStatus.inProgress),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.resendRequested()),
      expect: () => <PasswordRecoveryState>[],
      verify: (_) => verifyNever(() => requestCode(any())),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'sends a new code to the same email: the boxes clear, a confirmation, '
      'and 60 s again',
      build: build,
      seed: () => resendOpen.copyWith(
        code: const OtpInput.dirty('48'),
        // What A.6's field says now doesn't matter: the live code's email
        // does.
        email: const EmailInput.dirty('other@example.com'),
      ),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.resendRequested()),
      expect: () {
        final before = resendOpen.copyWith(
          code: const OtpInput.dirty('48'),
          email: const EmailInput.dirty('other@example.com'),
        );
        return [
          before.copyWith(status: FormzSubmissionStatus.inProgress),
          before.copyWith(
            code: const OtpInput.pure(),
            notice: RecoveryNotice.newCodeSent,
            resendAt: start.add(const Duration(seconds: 60)),
            resendRemaining: const Duration(seconds: 60),
          ),
        ];
      },
      verify: (_) {
        verify(
          () => requestCode(const RequestCodeParams(email: email)),
        ).called(1);
        expect(ticker.intervals, [const Duration(seconds: 1)]);
      },
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'ResendTooSoon only moves the wait: the code stays, no message '
      '(FR-034)',
      build: build,
      setUp: () => when(
        () => requestCode(any()),
      ).thenAnswer((_) async => const Right(ResendTooSoon(12))),
      seed: () => resendOpen.copyWith(code: const OtpInput.dirty('48')),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.resendRequested()),
      expect: () => [
        resendOpen.copyWith(
          code: const OtpInput.dirty('48'),
          status: FormzSubmissionStatus.inProgress,
        ),
        resendOpen.copyWith(
          code: const OtpInput.dirty('48'),
          resendAt: start.add(const Duration(seconds: 12)),
          resendRemaining: const Duration(seconds: 12),
        ),
      ],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'offline: the offline error, nothing sent',
      build: build,
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline)),
      seed: () => resendOpen,
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.resendRequested()),
      expect: () => [
        resendOpen.copyWith(
          status: FormzSubmissionStatus.failure,
          error: RecoveryError.offline,
        ),
      ],
      verify: (_) => verifyNever(() => requestCode(any())),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'a failed request shows its error and keeps the code',
      build: build,
      setUp: () => when(
        () => requestCode(any()),
      ).thenAnswer((_) async => const Left(Failure.timeout())),
      seed: () => resendOpen.copyWith(code: const OtpInput.dirty('48')),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.resendRequested()),
      verify: (bloc) {
        expect(bloc.state.error, RecoveryError.timeout);
        expect(bloc.state.code, const OtpInput.dirty('48'));
        expect(bloc.state.notice, isNull);
      },
    );

    test('ten resend taps send one request (SC-003)', () async {
      final reply = Completer<Either<Failure, RequestCodeOutcome>>();
      when(() => requestCode(any())).thenAnswer((_) => reply.future);
      final bloc = build()..emit(resendOpen);
      addTearDown(bloc.close);

      for (var i = 0; i < 10; i++) {
        bloc.add(const PasswordRecoveryEvent.resendRequested());
      }
      await pumpEventQueue();
      reply.complete(const Right(CodeSent()));
      await pumpEventQueue();

      verify(() => requestCode(any())).called(1);
    });
  });

  group('countdown on the code step', () {
    test('a resend restarts it, read from the clock on every tick', () async {
      final bloc = build()..emit(resendOpen);
      addTearDown(bloc.close);
      bloc.add(const PasswordRecoveryEvent.resendRequested());
      await pumpEventQueue();
      expect(bloc.state.resendRemaining, const Duration(seconds: 60));

      now = start.add(const Duration(seconds: 1));
      await ticker.tick();
      expect(bloc.state.resendRemaining, const Duration(seconds: 59));

      // Time in the background counts (spec edge case).
      now = start.add(const Duration(seconds: 59, milliseconds: 500));
      await ticker.tick();
      expect(
        bloc.state.resendRemaining,
        const Duration(milliseconds: 500),
      );

      now = start.add(const Duration(seconds: 60));
      await ticker.tick();
      expect(bloc.state.resendRemaining, isNull);
      expect(ticker.activeListeners, 0);
    });
  });

  group('BackRequested', () {
    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'back to the email step, with the email and the countdown kept '
      '(FR-010)',
      build: build,
      seed: () => typed.copyWith(
        status: FormzSubmissionStatus.failure,
        error: RecoveryError.codeInvalid,
        notice: RecoveryNotice.newCodeSent,
      ),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.backRequested()),
      expect: () => [onCode.copyWith(step: RecoveryStep.email)],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'is ignored while a check runs',
      build: build,
      seed: () => checking,
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.backRequested()),
      expect: () => <PasswordRecoveryState>[],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'is ignored on the email step, so a second way back is harmless',
      build: build,
      seed: () => onCode.copyWith(step: RecoveryStep.email),
      act: (bloc) => bloc
        ..add(const PasswordRecoveryEvent.backRequested())
        ..add(const PasswordRecoveryEvent.backRequested()),
      expect: () => <PasswordRecoveryState>[],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'then the same email inside the countdown opens the code step again '
      'and sends nothing',
      build: build,
      seed: () => onCode,
      act: (bloc) => bloc
        ..add(const PasswordRecoveryEvent.backRequested())
        ..add(const PasswordRecoveryEvent.emailSubmitted()),
      expect: () => [onCode.copyWith(step: RecoveryStep.email), onCode],
      verify: (_) => verifyNever(() => requestCode(any())),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'then a different email sends a code and restarts the countdown',
      build: build,
      seed: () => onCode,
      act: (bloc) => bloc
        ..add(const PasswordRecoveryEvent.backRequested())
        ..add(const PasswordRecoveryEvent.emailChanged('other@example.com'))
        ..add(const PasswordRecoveryEvent.emailSubmitted()),
      verify: (bloc) {
        verify(
          () => requestCode(
            const RequestCodeParams(email: 'other@example.com'),
          ),
        ).called(1);
        expect(bloc.state.step, RecoveryStep.code);
        expect(bloc.state.requestedEmail, 'other@example.com');
        expect(bloc.state.resendRemaining, const Duration(seconds: 60));
      },
    );
  });
}
