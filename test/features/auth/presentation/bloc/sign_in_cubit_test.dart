import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

void main() {
  late MockSignInUseCase signIn;
  late MockGetSignInAttemptsUseCase getAttempts;
  late MockGetConnectivityStatusUseCase getConnectivity;
  // The clock the cubit reads; tests move it by hand, next to the timers.
  late DateTime now;
  final start = DateTime.utc(2026, 10, 26, 12);

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(sampleSignIn);
  });

  setUp(() {
    signIn = MockSignInUseCase();
    getAttempts = MockGetSignInAttemptsUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    now = start;
    when(
      () => getAttempts(any()),
    ).thenAnswer((_) async => const Right(SignInAttempts.none));
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => signIn(any()),
    ).thenAnswer((_) async => Right(SignedIn(sampleSession)));
  });

  SignInCubit build() => SignInCubit(
    signIn: signIn,
    getAttempts: getAttempts,
    getConnectivity: getConnectivity,
    now: () => now,
  );

  void waitUntil(DateTime until) => when(
    () => getAttempts(any()),
  ).thenAnswer((_) async => Right(SignInAttempts(waitUntil: until)));

  Future<void> fill(SignInCubit cubit) async {
    cubit
      ..emailChanged('  Student@Example.com ')
      ..passwordChanged(' Pa55 word ');
  }

  // Moves the clock and the test's fake timers together.
  Future<void> advance(WidgetTester tester, Duration by) async {
    now = now.add(by);
    await tester.pump(by);
  }

  test('starts empty, untouched and idle', () {
    final cubit = build();
    addTearDown(cubit.close);
    expect(cubit.state, const SignInState());
    expect(cubit.state.isWaiting, isFalse);
  });

  group('init', () {
    blocTest<SignInCubit, SignInState>(
      'shows the banner and fills in the email',
      build: build,
      act: (cubit) => cubit.init(
        banner: SignInBanner.accountCreated,
        prefillEmail: 'student+003@example.com',
      ),
      expect: () => [
        const SignInState(
          banner: SignInBanner.accountCreated,
          email: EmailInput.dirty('student+003@example.com'),
        ),
      ],
    );

    blocTest<SignInCubit, SignInState>(
      'after a reset whose sign-in failed: the note and the email (004)',
      build: build,
      act: (cubit) => cubit.init(
        banner: SignInBanner.passwordUpdated,
        prefillEmail: 'student@example.com',
      ),
      expect: () => [
        const SignInState(
          banner: SignInBanner.passwordUpdated,
          email: EmailInput.dirty('student@example.com'),
        ),
      ],
    );

    blocTest<SignInCubit, SignInState>(
      'with nothing to show, changes nothing',
      build: build,
      act: (cubit) => cubit.init(),
      expect: () => const <SignInState>[],
    );

    blocTest<SignInCubit, SignInState>(
      'an ended wait is not picked up',
      setUp: () => waitUntil(start.subtract(const Duration(seconds: 1))),
      build: build,
      act: (cubit) => cubit.init(),
      expect: () => const <SignInState>[],
    );

    testWidgets('a running wait is picked up, even by a new cubit (SC-012)', (
      tester,
    ) async {
      waitUntil(start.add(const Duration(seconds: 12)));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.init();
      expect(cubit.state.waitRemaining, const Duration(seconds: 12));

      await advance(tester, const Duration(seconds: 1));
      expect(cubit.state.waitRemaining, const Duration(seconds: 11));

      await advance(tester, const Duration(seconds: 11));
      expect(cubit.state.waitRemaining, isNull);
      expect(cubit.state.isWaiting, isFalse);
    });
  });

  group('fields', () {
    blocTest<SignInCubit, SignInState>(
      'record the typed values as they are',
      build: build,
      act: fill,
      verify: (cubit) {
        expect(cubit.state.email.value, '  Student@Example.com ');
        expect(cubit.state.password.value, ' Pa55 word ');
        // Untouched: no message yet (FR-008).
        expect(cubit.state.emailError, isNull);
      },
    );

    blocTest<SignInCubit, SignInState>(
      'leaving a field shows its message; leaving again changes nothing',
      build: build,
      act: (cubit) => cubit
        ..emailChanged('student')
        ..fieldLeft(SignInField.email)
        ..fieldLeft(SignInField.email),
      expect: () => [
        const SignInState(email: EmailInput.dirty('student')),
        const SignInState(
          email: EmailInput.dirty('student'),
          touched: {SignInField.email},
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.emailError, EmailInputError.invalid);
        expect(cubit.state.passwordError, isNull);
      },
    );
  });

  group('submit', () {
    blocTest<SignInCubit, SignInState>(
      'with empty fields marks both touched and sends nothing',
      build: build,
      act: (cubit) => cubit.submit(),
      expect: () => [
        const SignInState(touched: {SignInField.email, SignInField.password}),
      ],
      verify: (cubit) {
        expect(cubit.state.emailError, EmailInputError.empty);
        expect(cubit.state.passwordError, RequiredPasswordInputError.empty);
        verifyNever(() => getConnectivity(any()));
        verifyNever(() => signIn(any()));
      },
    );

    blocTest<SignInCubit, SignInState>(
      'sends the normalized email and the untrimmed password, and keeps '
      'the session on success',
      build: build,
      act: (cubit) async {
        await fill(cubit);
        await cubit.submit();
      },
      skip: 2,
      expect: () => [
        isA<SignInState>().having(
          (s) => s.touched,
          'touched',
          SignInField.values.toSet(),
        ),
        isA<SignInState>().having(
          (s) => s.status,
          'status',
          FormzSubmissionStatus.inProgress,
        ),
        isA<SignInState>()
            .having((s) => s.status, 'status', FormzSubmissionStatus.success)
            .having((s) => s.session, 'session', sampleSession)
            .having((s) => s.error, 'error', isNull),
      ],
      verify: (_) => verify(
        () => signIn(
          const SignInParams(
            email: 'student@example.com',
            password: ' Pa55 word ',
          ),
        ),
      ).called(1),
    );

    blocTest<SignInCubit, SignInState>(
      'offline: shows the offline error and sends nothing',
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline)),
      build: build,
      act: (cubit) async {
        await fill(cubit);
        await cubit.submit();
      },
      verify: (cubit) {
        expect(cubit.state.error, SignInError.offline);
        expect(cubit.state.status, FormzSubmissionStatus.failure);
        // The values are kept for the next try.
        expect(cubit.state.password.value, ' Pa55 word ');
        verifyNever(() => signIn(any()));
      },
    );

    blocTest<SignInCubit, SignInState>(
      'an unreadable connectivity status still sends the request',
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown())),
      build: build,
      act: (cubit) async {
        await fill(cubit);
        await cubit.submit();
      },
      verify: (cubit) {
        expect(cubit.state.status, FormzSubmissionStatus.success);
        verify(() => signIn(any())).called(1);
      },
    );

    blocTest<SignInCubit, SignInState>(
      'wrong credentials: one error, the password cleared, the email kept '
      '(FR-013)',
      setUp: () => when(
        () => signIn(any()),
      ).thenAnswer((_) async => const Right(InvalidCredentials())),
      build: build,
      act: (cubit) async {
        await fill(cubit);
        await cubit.submit();
      },
      verify: (cubit) {
        final state = cubit.state;
        expect(state.error, SignInError.invalidCredentials);
        expect(state.status, FormzSubmissionStatus.failure);
        expect(state.password, const RequiredPasswordInput.pure());
        // The cleared field doesn't also say "Enter your password".
        expect(state.passwordError, isNull);
        expect(state.email.value, '  Student@Example.com ');
        expect(state.isWaiting, isFalse);
        // Read once by the failure, to see whether the wait started.
        verify(() => getAttempts(any())).called(1);
      },
    );

    testWidgets('the fifth wrong reply starts a 30-second wait', (
      tester,
    ) async {
      when(
        () => signIn(any()),
      ).thenAnswer((_) async => const Right(InvalidCredentials()));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.init();
      cubit.emailChanged('student@example.com');

      for (var i = 1; i <= SignInAttempts.maxFailures; i++) {
        if (i == SignInAttempts.maxFailures) {
          // What the use case recorded after the fifth reply.
          waitUntil(now.add(SignInAttempts.wait));
        }
        cubit.passwordChanged('wrong $i');
        await cubit.submit();
      }

      expect(cubit.state.waitRemaining, SignInAttempts.wait);
      expect(cubit.state.error, SignInError.invalidCredentials);
      verify(() => signIn(any())).called(SignInAttempts.maxFailures);

      // While waiting, a submit sends nothing and editing keeps the error.
      cubit.passwordChanged('right');
      await cubit.submit();
      verifyNever(() => signIn(any()));
      expect(cubit.state.error, SignInError.invalidCredentials);

      await advance(tester, const Duration(seconds: 29));
      expect(cubit.state.waitRemaining, const Duration(seconds: 1));

      await advance(tester, const Duration(seconds: 1));
      expect(cubit.state.isWaiting, isFalse);
      expect(cubit.state.error, isNull);
      expect(cubit.state.status, FormzSubmissionStatus.initial);

      await cubit.submit();
      verify(() => signIn(any())).called(1);
    });

    blocTest<SignInCubit, SignInState>(
      'the server refusing more attempts shows its own error',
      setUp: () => when(
        () => signIn(any()),
      ).thenAnswer((_) async => const Right(TooManyAttempts())),
      build: build,
      act: (cubit) async {
        await fill(cubit);
        await cubit.submit();
      },
      verify: (cubit) {
        expect(cubit.state.error, SignInError.tooManyAttempts);
        // Not a wrong password: it stays.
        expect(cubit.state.password.value, ' Pa55 word ');
      },
    );

    for (final (failure, error) in [
      (const Failure.network(), SignInError.offline),
      (const Failure.timeout(), SignInError.timeout),
      (const Failure.server(statusCode: 500), SignInError.server),
      (const Failure.validation(fieldErrors: {}), SignInError.server),
      (const Failure.unauthorized(), SignInError.server),
      (const Failure.cache(), SignInError.unknown),
      (const Failure.unknown(), SignInError.unknown),
    ]) {
      blocTest<SignInCubit, SignInState>(
        '${failure.runtimeType} → ${error.name}',
        setUp: () =>
            when(() => signIn(any())).thenAnswer((_) async => Left(failure)),
        build: build,
        act: (cubit) async {
          await fill(cubit);
          await cubit.submit();
        },
        verify: (cubit) {
          expect(cubit.state.error, error);
          expect(cubit.state.status, FormzSubmissionStatus.failure);
          expect(cubit.state.password.value, ' Pa55 word ');
        },
      );
    }

    blocTest<SignInCubit, SignInState>(
      'editing after an error clears it',
      setUp: () => when(
        () => signIn(any()),
      ).thenAnswer((_) async => const Left(Failure.timeout())),
      build: build,
      act: (cubit) async {
        await fill(cubit);
        await cubit.submit();
        cubit.emailChanged('student@example.com');
      },
      verify: (cubit) => expect(cubit.state.error, isNull),
    );

    test('10 rapid submits send 1 request (SC-006)', () async {
      final reply = Completer<Either<Failure, SignInOutcome>>();
      when(() => signIn(any())).thenAnswer((_) => reply.future);
      final cubit = build();
      addTearDown(cubit.close);
      await fill(cubit);

      final calls = [for (var i = 0; i < 10; i++) cubit.submit()];
      reply.complete(Right(SignedIn(sampleSession)));
      await Future.wait(calls);

      verify(() => getConnectivity(any())).called(1);
      verify(() => signIn(any())).called(1);
      expect(cubit.state.status, FormzSubmissionStatus.success);

      // Done: a later submit sends nothing either.
      await cubit.submit();
      verifyNever(() => signIn(any()));
    });

    test('a reply after close is dropped', () async {
      final reply = Completer<Either<Failure, SignInOutcome>>();
      when(() => signIn(any())).thenAnswer((_) => reply.future);
      final cubit = build();
      await fill(cubit);

      final submitted = cubit.submit();
      await pumpEventQueue();
      await cubit.close();
      reply.complete(const Right(InvalidCredentials()));
      await submitted;

      expect(cubit.state.status, FormzSubmissionStatus.inProgress);
    });
  });

  testWidgets('close stops the countdown', (tester) async {
    waitUntil(start.add(const Duration(seconds: 10)));
    final cubit = build();
    await cubit.init();
    await cubit.close();

    // No tick may emit on a closed cubit, which would throw.
    await advance(tester, const Duration(seconds: 10));
    expect(cubit.state.waitRemaining, const Duration(seconds: 10));
  });

  test('toString prints no email, password or session (FR-037)', () {
    final state = SignInState(
      email: const EmailInput.dirty('student+003@example.com'),
      password: const RequiredPasswordInput.dirty('Pa55word'),
      session: sampleSession,
      error: SignInError.invalidCredentials,
      waitRemaining: const Duration(seconds: 3),
    );

    final text = state.toString();
    expect(text, contains('invalidCredentials'));
    expect(text, contains('0:00:03'));
    for (final secret in [
      'student+003',
      'Pa55word',
      sampleSession.token,
      sampleStudent.firstName,
    ]) {
      expect(text, isNot(contains(secret)));
    }
  });
}
