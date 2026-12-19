import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/change_password_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/changed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/confirmed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_ticker.dart';
import '../../../../helpers/mocks.dart';

void main() {
  // Spaces are kept: passwords are sent exactly as typed.
  const current = ' Old-pa55 ';
  const fresh = 'New-pa55!';
  const params = ChangePasswordParams(
    currentPassword: current,
    newPassword: fresh,
  );

  late MockChangePasswordUseCase changePassword;
  late MockGetChangePasswordAttemptsUseCase getAttempts;
  late MockGetConnectivityStatusUseCase getConnectivity;
  late FakeTicker ticker;
  // The clock the cubit reads; tests move it by hand, next to the ticks.
  late DateTime now;
  final start = DateTime.utc(2026, 10, 29, 12);

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(params);
  });

  setUp(() {
    changePassword = MockChangePasswordUseCase();
    getAttempts = MockGetChangePasswordAttemptsUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    ticker = FakeTicker();
    now = start;
    when(
      () => getAttempts(any()),
    ).thenAnswer((_) async => const Right(ChangePasswordAttempts.none));
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => changePassword(any()),
    ).thenAnswer((_) async => const Right(PasswordChanged()));
  });

  ChangePasswordCubit build() => ChangePasswordCubit(
    changePassword: changePassword,
    getAttempts: getAttempts,
    getConnectivity: getConnectivity,
    ticker: ticker,
    now: () => now,
  );

  void waitUntil(DateTime until) => when(() => getAttempts(any())).thenAnswer(
    (_) async => Right(ChangePasswordAttempts(waitUntil: until)),
  );

  void reply(Either<Failure, ChangePasswordOutcome> result) =>
      when(() => changePassword(any())).thenAnswer((_) async => result);

  ChangePasswordCubit filled() => build()
    ..currentChanged(current)
    ..newPasswordChanged(fresh)
    ..confirmationChanged(fresh);

  // Moves the clock one second and ticks.
  Future<void> second() async {
    now = now.add(const Duration(seconds: 1));
    await ticker.tick();
  }

  test('starts empty, untouched and idle', () {
    final cubit = build();
    addTearDown(cubit.close);
    expect(cubit.state, const ChangePasswordState());
    expect(cubit.state.isWaiting, isFalse);
    expect(cubit.state.isBusy, isFalse);
  });

  test('toString holds none of the passwords (FR-032)', () {
    final cubit = filled();
    addTearDown(cubit.close);
    final text = cubit.state.toString();
    expect(text, isNot(contains('Old-pa55')));
    expect(text, isNot(contains('New-pa55')));
  });

  group('editing', () {
    test('the new password is checked against the current one', () {
      final cubit = build()
        ..newPasswordChanged(fresh)
        ..currentChanged(fresh);
      addTearDown(cubit.close);
      expect(
        cubit.state.newPassword.error,
        ChangedPasswordInputError.sameAsCurrent,
      );
      cubit.currentChanged(current);
      expect(cubit.state.newPassword.isValid, isTrue);
    });

    test('an untouched new password stays pure when the current changes', () {
      final cubit = build()..currentChanged(current);
      addTearDown(cubit.close);
      expect(cubit.state.newPassword.isPure, isTrue);
      expect(cubit.state.newPassword.current, current);
    });

    test('the confirmation follows the new password', () {
      final cubit = build()
        ..newPasswordChanged(fresh)
        ..confirmationChanged(fresh);
      addTearDown(cubit.close);
      expect(cubit.state.passwordsMatch, isTrue);
      cubit.newPasswordChanged('$fresh!');
      expect(
        cubit.state.confirmation.error,
        ConfirmedPasswordInputError.mismatch,
      );
      expect(cubit.state.passwordsMatch, isFalse);
    });

    test('messages show only for fields left once', () {
      final cubit = build()..newPasswordChanged('short');
      addTearDown(cubit.close);
      expect(cubit.state.newPasswordError, isNull);
      cubit.fieldLeft(ChangePasswordField.newPassword);
      expect(
        cubit.state.newPasswordError,
        ChangedPasswordInputError.tooShort,
      );
      expect(cubit.state.currentError, isNull);
      expect(cubit.state.confirmationError, isNull);
    });

    blocTest<ChangePasswordCubit, ChangePasswordState>(
      'leaving a field twice emits once',
      build: build,
      act: (cubit) => cubit
        ..fieldLeft(ChangePasswordField.current)
        ..fieldLeft(ChangePasswordField.current),
      expect: () => [
        const ChangePasswordState(touched: {ChangePasswordField.current}),
      ],
    );

    test('editing clears a past error', () async {
      reply(const Left(Failure.server(statusCode: 500)));
      final cubit = filled();
      addTearDown(cubit.close);
      await cubit.submit();
      expect(cubit.state.error, ChangePasswordError.server);
      cubit.confirmationChanged(fresh);
      expect(cubit.state.error, isNull);
    });
  });

  group('submit', () {
    test('an invalid form shows every message and sends nothing', () async {
      final cubit = build()..newPasswordChanged('short');
      addTearDown(cubit.close);
      await cubit.submit();
      expect(cubit.state.touched, ChangePasswordField.values.toSet());
      expect(cubit.state.currentError, RequiredPasswordInputError.empty);
      expect(
        cubit.state.newPasswordError,
        ChangedPasswordInputError.tooShort,
      );
      expect(
        cubit.state.confirmationError,
        ConfirmedPasswordInputError.empty,
      );
      expect(cubit.state.status, FormzSubmissionStatus.initial);
      verifyNever(() => getConnectivity(any()));
      verifyNever(() => changePassword(any()));
    });

    test('the same password as the current one is not sent (FR-022)', () async {
      final cubit = build()
        ..currentChanged(current)
        ..newPasswordChanged(current)
        ..confirmationChanged(current);
      addTearDown(cubit.close);
      await cubit.submit();
      expect(
        cubit.state.newPasswordError,
        ChangedPasswordInputError.sameAsCurrent,
      );
      verifyNever(() => changePassword(any()));
    });

    test('success: busy, then success; sent exactly as typed', () async {
      final cubit = filled();
      addTearDown(cubit.close);
      final statuses = <FormzSubmissionStatus>[];
      final sub = cubit.stream.listen((s) => statuses.add(s.status));
      addTearDown(sub.cancel);
      await cubit.submit();
      expect(statuses, [
        FormzSubmissionStatus.initial,
        FormzSubmissionStatus.inProgress,
        FormzSubmissionStatus.success,
      ]);
      expect(cubit.state.error, isNull);
      verify(() => changePassword(params)).called(1);
    });

    test('after success, another submit sends nothing', () async {
      final cubit = filled();
      addTearDown(cubit.close);
      await cubit.submit();
      await cubit.submit();
      verify(() => changePassword(any())).called(1);
    });

    test('ten submits in a row send one request', () async {
      final reply = Completer<Either<Failure, ChangePasswordOutcome>>();
      when(() => changePassword(any())).thenAnswer((_) => reply.future);
      final cubit = filled();
      addTearDown(cubit.close);
      final submits = [for (var i = 0; i < 10; i++) cubit.submit()];
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.isBusy, isTrue);
      reply.complete(const Right(PasswordChanged()));
      await Future.wait(submits);
      verify(() => getConnectivity(any())).called(1);
      verify(() => changePassword(any())).called(1);
    });

    test('offline: nothing is sent and the values stay', () async {
      when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));
      final cubit = filled();
      addTearDown(cubit.close);
      await cubit.submit();
      expect(cubit.state.error, ChangePasswordError.offline);
      expect(cubit.state.status, FormzSubmissionStatus.failure);
      expect(cubit.state.current.value, current);
      expect(cubit.state.newPassword.value, fresh);
      verifyNever(() => changePassword(any()));
    });

    test('an unreadable connectivity status lets the request decide', () async {
      when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
      final cubit = filled();
      addTearDown(cubit.close);
      await cubit.submit();
      expect(cubit.state.status, FormzSubmissionStatus.success);
    });
  });

  group('wrong current password (FR-021)', () {
    test('clears only the current password, with its message', () async {
      reply(const Right(WrongCurrentPassword()));
      final cubit = filled();
      addTearDown(cubit.close);
      await cubit.submit();
      final state = cubit.state;
      expect(state.status, FormzSubmissionStatus.failure);
      expect(state.error, ChangePasswordError.wrongCurrent);
      expect(state.current, const RequiredPasswordInput.pure());
      expect(state.newPassword.value, fresh);
      expect(state.newPassword.current, '');
      expect(state.confirmation.value, fresh);
      // The cleared field's "required" message isn't shown over the error.
      expect(state.currentError, isNull);
      expect(state.isWaiting, isFalse);
    });

    test('the fifth starts the 30 s wait, counted down by the clock', () async {
      reply(const Right(WrongCurrentPassword()));
      final cubit = filled();
      addTearDown(cubit.close);
      waitUntil(start.add(ChangePasswordAttempts.wait));
      await cubit.submit();
      expect(cubit.state.isWaiting, isTrue);
      expect(cubit.state.waitRemaining, const Duration(seconds: 30));
      expect(ticker.intervals, [const Duration(seconds: 1)]);

      await second();
      expect(cubit.state.waitRemaining, const Duration(seconds: 29));

      // A late tick reads the clock rather than counting one second.
      now = now.add(const Duration(seconds: 5));
      await ticker.tick();
      expect(cubit.state.waitRemaining, const Duration(seconds: 24));

      // Submits do nothing while waiting, and editing keeps the error.
      cubit
        ..currentChanged(current)
        ..newPasswordChanged(fresh);
      await cubit.submit();
      verify(() => changePassword(any())).called(1);
      expect(cubit.state.error, ChangePasswordError.wrongCurrent);

      now = start.add(ChangePasswordAttempts.wait);
      await ticker.tick();
      expect(cubit.state.isWaiting, isFalse);
      expect(cubit.state.status, FormzSubmissionStatus.initial);
      expect(cubit.state.error, isNull);
      expect(ticker.activeListeners, 0);

      reply(const Right(PasswordChanged()));
      await cubit.submit();
      expect(cubit.state.status, FormzSubmissionStatus.success);
    });
  });

  group('init', () {
    test('picks up a wait that is still running (a new cubit)', () async {
      waitUntil(start.add(const Duration(seconds: 12)));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.init();
      expect(cubit.state.waitRemaining, const Duration(seconds: 12));
      await second();
      expect(cubit.state.waitRemaining, const Duration(seconds: 11));
    });

    blocTest<ChangePasswordCubit, ChangePasswordState>(
      'an ended wait is not picked up',
      setUp: () => waitUntil(start.subtract(const Duration(seconds: 1))),
      build: build,
      act: (cubit) => cubit.init(),
      expect: () => const <ChangePasswordState>[],
      verify: (_) => expect(ticker.intervals, isEmpty),
    );

    blocTest<ChangePasswordCubit, ChangePasswordState>(
      'an unreadable count means no wait',
      setUp: () => when(
        () => getAttempts(any()),
      ).thenAnswer((_) async => const Left(Failure.cache())),
      build: build,
      act: (cubit) => cubit.init(),
      expect: () => const <ChangePasswordState>[],
    );

    test('closing stops the countdown', () async {
      waitUntil(start.add(const Duration(seconds: 12)));
      final cubit = build();
      await cubit.init();
      expect(ticker.activeListeners, 1);
      await cubit.close();
      expect(ticker.activeListeners, 0);
    });
  });

  group('failures', () {
    final cases = <String, (Failure, ChangePasswordError)>{
      'a refused new password (FR-015)': (
        const Failure.validation(
          fieldErrors: {
            'NewPassword': ['Passwords must have at least one digit.'],
          },
        ),
        ChangePasswordError.passwordRejected,
      ),
      'a validation error on another field': (
        const Failure.validation(
          fieldErrors: {
            'CurrentPassword': ['The CurrentPassword field is required.'],
          },
        ),
        ChangePasswordError.server,
      ),
      'a 429 (FR-034)': (
        const Failure.server(statusCode: 429),
        ChangePasswordError.tooManyAttempts,
      ),
      'a dropped connection': (
        const Failure.network(),
        ChangePasswordError.offline,
      ),
      'a timeout': (const Failure.timeout(), ChangePasswordError.timeout),
      'a 500': (
        const Failure.server(statusCode: 500),
        ChangePasswordError.server,
      ),
      'a cache failure': (const Failure.cache(), ChangePasswordError.unknown),
      'anything else': (const Failure.unknown(), ChangePasswordError.unknown),
    };

    for (final MapEntry(key: name, value: (failure, error)) in cases.entries) {
      test('$name → $error, values kept', () async {
        reply(Left(failure));
        final cubit = filled();
        addTearDown(cubit.close);
        await cubit.submit();
        expect(cubit.state.status, FormzSubmissionStatus.failure);
        expect(cubit.state.error, error);
        expect(cubit.state.current.value, current);
        expect(cubit.state.newPassword.value, fresh);
        verifyNever(() => getAttempts(any()));
      });
    }

    test('a 401 shows nothing: the expiry flow takes over (FR-026)', () async {
      reply(const Left(Failure.unauthorized()));
      final cubit = filled();
      addTearDown(cubit.close);
      await cubit.submit();
      expect(cubit.state.status, FormzSubmissionStatus.failure);
      expect(cubit.state.error, isNull);
    });

    test('a request ending after close emits nothing', () async {
      final reply = Completer<Either<Failure, ChangePasswordOutcome>>();
      when(() => changePassword(any())).thenAnswer((_) => reply.future);
      final cubit = filled();
      final submit = cubit.submit();
      await Future<void>.delayed(Duration.zero);
      await cubit.close();
      reply.complete(const Right(WrongCurrentPassword()));
      await submit;
      verifyNever(() => getAttempts(any()));
    });
  });
}
