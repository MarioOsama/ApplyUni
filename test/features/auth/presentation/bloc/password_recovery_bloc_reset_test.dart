import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/confirmed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/new_password_input.dart';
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

/// The new-password step and the end of the flow (T032, data-model §7).
void main() {
  late MockResetPasswordUseCase resetPassword;
  late MockGetConnectivityStatusUseCase getConnectivity;
  final start = DateTime.utc(2026, 10, 28, 12);
  const email = 'student@example.com';
  const code = '481516';
  // Spaces count: the password is sent exactly as typed.
  const password = ' Pa55 word ';
  const params = ResetPasswordParams(
    email: email,
    code: code,
    newPassword: password,
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(params);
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
  });

  PasswordRecoveryBloc build() => PasswordRecoveryBloc(
    mode: RecoveryMode.public,
    requestCode: MockRequestResetCodeUseCase(),
    verifyCode: MockVerifyResetCodeUseCase(),
    resetPassword: resetPassword,
    getConnectivity: getConnectivity,
    ticker: FakeTicker(),
    now: () => start,
  );

  void resets(Either<Failure, ResetPasswordOutcome> reply) =>
      when(() => resetPassword(any())).thenAnswer((_) async => reply);

  // A.8 right after the code was accepted, with 42 s of the countdown left.
  final onNew = PasswordRecoveryState(
    step: RecoveryStep.newPassword,
    email: const EmailInput.dirty(email),
    requestedEmail: email,
    code: const OtpInput.dirty(code),
    acceptedCode: code,
    resendAt: start.add(const Duration(seconds: 42)),
    resendRemaining: const Duration(seconds: 42),
    touched: const {RecoveryField.email},
  );
  const allTouched = {
    RecoveryField.email,
    RecoveryField.newPassword,
    RecoveryField.confirmation,
  };
  final filled = onNew.copyWith(
    newPassword: const NewPasswordInput.dirty(password),
    confirmation: const ConfirmedPasswordInput.dirty(
      password: password,
      value: password,
    ),
  );
  final submitted = filled.copyWith(touched: allTouched);
  final saving = submitted.copyWith(status: FormzSubmissionStatus.inProgress);

  group('typing', () {
    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'the new password is kept as typed, and the confirmation follows it',
      build: build,
      seed: () => onNew.copyWith(
        confirmation: const ConfirmedPasswordInput.dirty(
          password: 'Pa55',
          value: 'Pa55 word!',
        ),
        status: FormzSubmissionStatus.failure,
        error: RecoveryError.passwordRejected,
      ),
      act: (bloc) => bloc.add(
        const PasswordRecoveryEvent.newPasswordChanged('Pa55 word!'),
      ),
      expect: () => [
        onNew.copyWith(
          newPassword: const NewPasswordInput.dirty('Pa55 word!'),
          confirmation: const ConfirmedPasswordInput.dirty(
            password: 'Pa55 word!',
            value: 'Pa55 word!',
          ),
        ),
      ],
      verify: (bloc) => expect(bloc.state.passwordsMatch, isTrue),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'a confirmation that differs does not match',
      build: build,
      seed: () =>
          onNew.copyWith(newPassword: const NewPasswordInput.dirty(password)),
      act: (bloc) =>
          bloc.add(const PasswordRecoveryEvent.confirmationChanged('Pa55')),
      expect: () => [
        onNew.copyWith(
          newPassword: const NewPasswordInput.dirty(password),
          confirmation: const ConfirmedPasswordInput.dirty(
            password: password,
            value: 'Pa55',
          ),
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.passwordsMatch, isFalse);
        expect(
          bloc.state.confirmation.error,
          ConfirmedPasswordInputError.mismatch,
        );
        // Not shown until the field is left or the form sent.
        expect(bloc.state.confirmationError, isNull);
      },
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'ignored on another step, and while a reset runs',
      build: build,
      seed: () => saving,
      act: (bloc) => bloc
        ..add(const PasswordRecoveryEvent.newPasswordChanged('x'))
        ..add(const PasswordRecoveryEvent.confirmationChanged('x')),
      expect: () => <PasswordRecoveryState>[],
    );
  });

  group('NewPasswordSubmitted', () {
    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'a password that breaks a rule: both messages show, nothing is sent',
      build: build,
      seed: () => onNew.copyWith(
        newPassword: const NewPasswordInput.dirty('password'),
        confirmation: const ConfirmedPasswordInput.dirty(
          password: 'password',
          value: 'password',
        ),
      ),
      act: (bloc) =>
          bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted()),
      expect: () => [
        onNew.copyWith(
          newPassword: const NewPasswordInput.dirty('password'),
          confirmation: const ConfirmedPasswordInput.dirty(
            password: 'password',
            value: 'password',
          ),
          touched: allTouched,
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.newPasswordError, NewPasswordInputError.weak);
        verifyNever(() => resetPassword(any()));
      },
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'a confirmation that differs: nothing is sent',
      build: build,
      seed: () => filled.copyWith(
        confirmation: const ConfirmedPasswordInput.dirty(
          password: password,
          value: 'Pa55',
        ),
      ),
      act: (bloc) =>
          bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted()),
      verify: (bloc) {
        expect(
          bloc.state.confirmationError,
          ConfirmedPasswordInputError.mismatch,
        );
        verifyNever(() => resetPassword(any()));
      },
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'offline: the message, the values kept, nothing sent',
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline)),
      build: build,
      seed: () => filled,
      act: (bloc) =>
          bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted()),
      expect: () => [
        submitted,
        submitted.copyWith(
          status: FormzSubmissionStatus.failure,
          error: RecoveryError.offline,
        ),
      ],
      verify: (_) => verifyNever(() => resetPassword(any())),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'reset and signed in → done, with the session for A.9 (FR-018)',
      build: build,
      seed: () => filled,
      act: (bloc) =>
          bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted()),
      expect: () => [
        submitted,
        saving,
        submitted.copyWith(
          step: RecoveryStep.done,
          status: FormzSubmissionStatus.success,
          session: sampleSession,
        ),
      ],
      verify: (_) => verify(() => resetPassword(params)).called(1),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'reset but the sign-in failed → the exit for Sign in, the email kept '
      '(FR-019)',
      setUp: () => resets(const Right(PasswordResetButSignInFailed(email))),
      build: build,
      seed: () => filled,
      act: (bloc) =>
          bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted()),
      expect: () => [
        submitted,
        saving,
        submitted.copyWith(
          status: FormzSubmissionStatus.success,
          exit: RecoveryExit.signInFailed,
        ),
      ],
      verify: (bloc) => expect(bloc.state.requestedEmail, email),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      "own account, the account's email: done, with the session",
      build: build,
      seed: () =>
          filled.copyWith(mode: RecoveryMode.ownAccount, emailFixed: true),
      act: (bloc) =>
          bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted()),
      verify: (bloc) {
        expect(bloc.state.step, RecoveryStep.done);
        expect(bloc.state.session, sampleSession);
        expect(bloc.state.exit, isNull);
      },
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'own account, a typed email: the exit for Sign in, the session not '
      'kept (Maro, 2026-10-29)',
      build: build,
      seed: () => filled.copyWith(mode: RecoveryMode.ownAccount),
      act: (bloc) =>
          bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted()),
      expect: () => [
        submitted.copyWith(mode: RecoveryMode.ownAccount),
        saving.copyWith(mode: RecoveryMode.ownAccount),
        submitted.copyWith(
          mode: RecoveryMode.ownAccount,
          status: FormzSubmissionStatus.success,
          exit: RecoveryExit.signInFailed,
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.session, isNull);
        expect(bloc.state.requestedEmail, email);
      },
    );

    for (final (reason, error) in [
      (const CodeInvalid(), RecoveryError.codeInvalid),
      (const CodeExpired(), RecoveryError.codeExpired),
      (const CodeAttemptsExceeded(), RecoveryError.codeAttemptsExceeded),
    ]) {
      blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
        'the code refused at reset (${reason.runtimeType}) → the code step '
        'with its message; boxes and passwords empty, the countdown kept '
        '(FR-014)',
        setUp: () => resets(Right(ResetCodeRejected(reason))),
        build: build,
        seed: () => filled,
        act: (bloc) =>
            bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted()),
        expect: () => [
          submitted,
          saving,
          onNew.copyWith(
            step: RecoveryStep.code,
            code: const OtpInput.pure(),
            acceptedCode: null,
            status: FormzSubmissionStatus.failure,
            error: error,
          ),
        ],
      );
    }

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'the server refuses the password → the field is marked, the values '
      'kept (FR-015)',
      setUp: () => resets(
        const Left(
          Failure.validation(
            fieldErrors: {
              'NewPassword': ['Passwords must be at least 6 characters.'],
            },
          ),
        ),
      ),
      build: build,
      seed: () => filled,
      act: (bloc) =>
          bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted()),
      expect: () => [
        submitted,
        saving,
        submitted.copyWith(
          status: FormzSubmissionStatus.failure,
          error: RecoveryError.passwordRejected,
        ),
      ],
    );

    for (final (name, failure, error) in [
      (
        'a malformed request (other keys)',
        const Failure.validation(
          fieldErrors: {
            'Otp': ['The Otp field is required.'],
            'NewPassword': ['The NewPassword field is required.'],
          },
        ),
        RecoveryError.server,
      ),
      ('a limit (429)', const Failure.server(statusCode: 429), null),
      ('a timeout', const Failure.timeout(), RecoveryError.timeout),
      ('no network', const Failure.network(), RecoveryError.offline),
    ]) {
      blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
        '$name → its message, the values kept',
        setUp: () => resets(Left(failure)),
        build: build,
        seed: () => filled,
        act: (bloc) =>
            bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted()),
        expect: () => [
          submitted,
          saving,
          submitted.copyWith(
            status: FormzSubmissionStatus.failure,
            error: error ?? RecoveryError.tooManyAttempts,
          ),
        ],
      );
    }

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'ten taps → one reset (SC-003)',
      setUp: () {
        final reply = Completer<Either<Failure, ResetPasswordOutcome>>();
        when(() => resetPassword(any())).thenAnswer((_) => reply.future);
        addTearDown(
          () => reply.complete(Right(PasswordResetAndSignedIn(sampleSession))),
        );
      },
      build: build,
      seed: () => filled,
      act: (bloc) {
        for (var i = 0; i < 10; i++) {
          bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted());
        }
      },
      verify: (_) => verify(() => resetPassword(any())).called(1),
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'without an accepted code (not on A.8) → nothing is sent',
      build: build,
      seed: () => filled.copyWith(acceptedCode: null),
      act: (bloc) =>
          bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted()),
      expect: () => <PasswordRecoveryState>[],
      verify: (_) => verifyNever(() => resetPassword(any())),
    );
  });

  group('BackRequested on A.8', () {
    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      '→ the code step with empty boxes, no accepted code, no passwords; '
      'the countdown kept (FR-016)',
      build: build,
      seed: () => submitted.copyWith(
        status: FormzSubmissionStatus.failure,
        error: RecoveryError.passwordRejected,
      ),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.backRequested()),
      expect: () => [
        onNew.copyWith(
          step: RecoveryStep.code,
          code: const OtpInput.pure(),
          acceptedCode: null,
        ),
      ],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'ignored while a reset runs',
      build: build,
      seed: () => saving,
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.backRequested()),
      expect: () => <PasswordRecoveryState>[],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'ignored on A.9',
      build: build,
      seed: () => onNew.copyWith(
        step: RecoveryStep.done,
        session: sampleSession,
      ),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.backRequested()),
      expect: () => <PasswordRecoveryState>[],
    );
  });

  group('ContinueRequested on A.9', () {
    final done = submitted.copyWith(
      step: RecoveryStep.done,
      status: FormzSubmissionStatus.success,
      session: sampleSession,
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'once → the exit that hands the session over; twice → still once',
      build: build,
      seed: () => done,
      act: (bloc) => bloc
        ..add(const PasswordRecoveryEvent.continueRequested())
        ..add(const PasswordRecoveryEvent.continueRequested()),
      expect: () => [done.copyWith(exit: RecoveryExit.continued)],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'before A.9 → ignored',
      build: build,
      seed: () => filled,
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.continueRequested()),
      expect: () => <PasswordRecoveryState>[],
    );

    blocTest<PasswordRecoveryBloc, PasswordRecoveryState>(
      'FlowExited then drops the session and the exit (FR-029)',
      build: build,
      seed: () => done.copyWith(exit: RecoveryExit.continued),
      act: (bloc) => bloc.add(const PasswordRecoveryEvent.flowExited()),
      expect: () => [const PasswordRecoveryState()],
    );
  });

  test('the state never shows a password, the code or the email', () {
    final shown = submitted
        .copyWith(session: sampleSession, exit: RecoveryExit.continued)
        .toString();
    for (final secret in [password.trim(), code, email]) {
      expect(shown, isNot(contains(secret)));
    }
  });
}
