import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../delete_account_test_setup.dart';

/// Confirm it's you (spec 009 T054): the mode of each account, every
/// outcome, one request at a time, offline, and the wait it shares with
/// Change password.
void main() {
  final start = DateTime.utc(2026, 12, 10, 12);
  late FakeDeleteAccount fake;
  late DateTime now;

  setUp(() {
    now = start;
    fake = FakeDeleteAccount()..now = () => now;
  });

  Future<DeleteAccountCubit> loaded({
    SignInMethods methods = const SignInMethods(),
    List<SocialProvider> available = const [
      SocialProvider.google,
      SocialProvider.apple,
    ],
  }) async {
    fake = FakeDeleteAccount(methods: methods, available: available)
      ..now = () => now;
    final cubit = fake.cubit();
    addTearDown(cubit.close);
    await cubit.load();
    return cubit;
  }

  void answer(Either<Failure, DeleteAccountResult> result) => when(
    () => fake.deleteAccount(any()),
  ).thenAnswer((_) async => result);

  void verifySentOnce(DeleteAccountParams params) =>
      verify(() => fake.deleteAccount(params)).called(1);

  void verifyNothingSent() => verifyNever(() => fake.deleteAccount(any()));

  group('the mode', () {
    final cases =
        <
          (
            String,
            SignInMethods,
            List<SocialProvider>,
            DeleteAccountMode,
            SocialProvider?,
          )
        >[
          (
            'a password account',
            const SignInMethods(),
            const [SocialProvider.google, SocialProvider.apple],
            DeleteAccountMode.password,
            null,
          ),
          (
            'a password account with Google only: Google is not asked for',
            const SignInMethods(google: true),
            const [SocialProvider.google, SocialProvider.apple],
            DeleteAccountMode.password,
            null,
          ),
          (
            'a password account known to be linked to Apple, on an iPhone',
            const SignInMethods(apple: true),
            const [SocialProvider.google, SocialProvider.apple],
            DeleteAccountMode.passwordAndApple,
            SocialProvider.apple,
          ),
          (
            'the same account on Android, which cannot ask Apple',
            const SignInMethods(apple: true),
            const [SocialProvider.google],
            DeleteAccountMode.password,
            null,
          ),
          (
            'a Google-only account',
            const SignInMethods(password: false, google: true),
            const [SocialProvider.google, SocialProvider.apple],
            DeleteAccountMode.provider,
            SocialProvider.google,
          ),
          (
            'an Apple-only account',
            const SignInMethods(password: false, apple: true),
            const [SocialProvider.google, SocialProvider.apple],
            DeleteAccountMode.provider,
            SocialProvider.apple,
          ),
          (
            'both providers known: Apple, which can withdraw its access',
            const SignInMethods(password: false, google: true, apple: true),
            const [SocialProvider.google, SocialProvider.apple],
            DeleteAccountMode.provider,
            SocialProvider.apple,
          ),
          (
            'both known on Android: Google',
            const SignInMethods(password: false, google: true, apple: true),
            const [SocialProvider.google],
            DeleteAccountMode.provider,
            SocialProvider.google,
          ),
          (
            'a provider-only account the phone knows nothing about: Google',
            const SignInMethods(password: false),
            const [SocialProvider.google, SocialProvider.apple],
            DeleteAccountMode.provider,
            SocialProvider.google,
          ),
        ];
    for (final (label, methods, available, mode, provider) in cases) {
      test('$label → $mode', () async {
        final cubit = await loaded(methods: methods, available: available);

        expect(cubit.state.mode, mode);
        expect(cubit.state.provider, provider);
      });
    }

    test('no session: the mode stays unset', () async {
      when(
        () => fake.getMethods(any()),
      ).thenAnswer((_) async => const Right(null));
      final cubit = fake.cubit();
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state.mode, isNull);
    });
  });

  group('with a password (AD.3, AD.4)', () {
    test('an empty password shows its message and sends nothing', () async {
      final cubit = await loaded();

      await cubit.submitPassword();

      expect(cubit.state.passwordError, RequiredPasswordInputError.empty);
      verifyNothingSent();
    });

    test('the right password sends it exactly as typed and ends in success '
        '(AD.6 then AD.8)', () async {
      final cubit = await loaded();
      final states = <DeleteAccountState>[];
      cubit.stream.listen(states.add);

      cubit.passwordChanged(' pa ss ');
      await cubit.submitPassword();
      await pumpEventQueue();

      verifySentOnce(const DeleteAccountParams.password(' pa ss '));
      expect(
        states.map((s) => s.status),
        containsAllInOrder([
          FormzSubmissionStatus.inProgress,
          FormzSubmissionStatus.success,
        ]),
      );
      expect(cubit.state.isDeleted, isTrue);
    });

    test('a wrong password clears the field, shows AD.4 and starts no wait '
        'before the fifth', () async {
      final cubit = await loaded();
      answer(const Right(DeleteAccountWrongPassword()));

      cubit.passwordChanged('nope');
      await cubit.submitPassword();

      expect(cubit.state.error, DeleteAccountError.wrongPassword);
      expect(cubit.state.password.value, isEmpty);
      expect(cubit.state.status, FormzSubmissionStatus.failure);
      expect(cubit.state.isWaiting, isFalse);
      // Reads the change-password count, never the sign-in one.
      verify(() => fake.getAttempts(any())).called(greaterThan(1));
    });

    test('the fifth wrong password starts the 30 s wait, which counts down '
        'and ends', () async {
      final cubit = await loaded();
      answer(const Right(DeleteAccountWrongPassword()));
      when(() => fake.getAttempts(any())).thenAnswer(
        (_) async => Right(
          ChangePasswordAttempts(
            waitUntil: start.add(ChangePasswordAttempts.wait),
          ),
        ),
      );

      cubit.passwordChanged('nope');
      await cubit.submitPassword();

      expect(cubit.state.waitRemaining, ChangePasswordAttempts.wait);
      now = start.add(const Duration(seconds: 10));
      await fake.ticker.tick();
      expect(cubit.state.waitRemaining, const Duration(seconds: 20));

      // Nothing is sent while waiting.
      clearInteractions(fake.deleteAccount);
      cubit.passwordChanged('again');
      await cubit.submitPassword();
      verifyNothingSent();

      now = start.add(const Duration(seconds: 31));
      await fake.ticker.tick();
      expect(cubit.state.isWaiting, isFalse);
      expect(cubit.state.status, FormzSubmissionStatus.initial);
      expect(fake.ticker.activeListeners, 0);
    });

    test('a wait from before a restart is picked up on load', () async {
      when(() => fake.getAttempts(any())).thenAnswer(
        (_) async => Right(
          ChangePasswordAttempts(
            waitUntil: start.add(const Duration(seconds: 12)),
          ),
        ),
      );
      final cubit = fake.cubit();
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state.waitRemaining, const Duration(seconds: 12));
    });

    test('a server failure is AD.7: the password stays, nothing changed, '
        'and a retry sends again', () async {
      final cubit = await loaded();
      answer(const Left(Failure.server(statusCode: 500)));

      cubit.passwordChanged('right');
      await cubit.submitPassword();

      expect(cubit.state.error, DeleteAccountError.failed);
      expect(cubit.state.password.value, 'right');

      answer(const Right(DeleteAccountDone()));
      await cubit.submitPassword();

      expect(cubit.state.isDeleted, isTrue);
      verify(() => fake.deleteAccount(any())).called(2);
    });

    test('a timeout and a lost connection are AD.7 too', () async {
      for (final failure in const [Failure.timeout(), Failure.network()]) {
        final cubit = await loaded();
        answer(Left(failure));

        cubit.passwordChanged('right');
        await cubit.submitPassword();

        expect(cubit.state.error, DeleteAccountError.failed);
      }
    });

    test('a 401 shows nothing: the expiry flow leaves the screen', () async {
      final cubit = await loaded();
      answer(const Left(Failure.unauthorized()));

      cubit.passwordChanged('right');
      await cubit.submitPassword();

      expect(cubit.state.error, isNull);
      expect(cubit.state.status, FormzSubmissionStatus.failure);
    });

    test(
      'offline: nothing is sent and the offline error shows (AD.9)',
      () async {
        final cubit = await loaded();
        when(() => fake.connectivity(any())).thenAnswer(
          (_) async => const Right(ConnectivityStatus.offline),
        );

        cubit.passwordChanged('right');
        await cubit.submitPassword();

        expect(cubit.state.error, DeleteAccountError.offline);
        verifyNothingSent();

        // Back online, the same tap goes through.
        when(() => fake.connectivity(any())).thenAnswer(
          (_) async => const Right(ConnectivityStatus.online),
        );
        await cubit.submitPassword();
        verifySentOnce(const DeleteAccountParams.password('right'));
      },
    );

    test('an unreadable connectivity status lets the request decide', () async {
      final cubit = await loaded();
      when(() => fake.connectivity(any())).thenAnswer(
        (_) async => const Left(Failure.unknown()),
      );

      cubit.passwordChanged('right');
      await cubit.submitPassword();

      verifySentOnce(const DeleteAccountParams.password('right'));
    });

    test('two taps in the same frame send one request (FR-028)', () async {
      final cubit = await loaded();
      final gate = Completer<Either<Failure, DeleteAccountResult>>();
      when(() => fake.deleteAccount(any())).thenAnswer((_) => gate.future);

      cubit.passwordChanged('right');
      final first = cubit.submitPassword();
      final second = cubit.submitPassword();
      await pumpEventQueue();
      expect(cubit.state.isBusy, isTrue);
      await cubit.submitPassword();
      gate.complete(const Right(DeleteAccountDone()));
      await Future.wait([first, second]);

      verify(() => fake.deleteAccount(any())).called(1);
    });

    test("editing the password clears a past error, but not the wait's "
        'explanation', () async {
      final cubit = await loaded();
      answer(const Left(Failure.server(statusCode: 500)));
      cubit.passwordChanged('right');
      await cubit.submitPassword();
      expect(cubit.state.error, isNotNull);

      cubit.passwordChanged('righ');

      expect(cubit.state.error, isNull);
    });

    test("the field's message shows once it is left", () async {
      final cubit = await loaded();
      expect(cubit.state.passwordError, isNull);

      cubit.passwordLeft();

      expect(cubit.state.passwordError, RequiredPasswordInputError.empty);
    });

    test('the cubit never prints the password', () async {
      final cubit = await loaded();

      cubit.passwordChanged('Zq-secret-pw');

      expect('${cubit.state}', isNot(contains('Zq-secret-pw')));
    });
  });

  group('with a password and Apple (AD.5b)', () {
    const apple = SignInMethods(apple: true);

    test(
      'the first tap sends nothing and goes on to "One more step"',
      () async {
        final cubit = await loaded(methods: apple);

        cubit.passwordChanged('right');
        await cubit.submitPassword();

        expect(cubit.state.appleStep, isTrue);
        expect(cubit.state.status, FormzSubmissionStatus.initial);
        verifyNothingSent();
      },
    );

    test('an empty password does not go on', () async {
      final cubit = await loaded(methods: apple);

      await cubit.submitPassword();

      expect(cubit.state.appleStep, isFalse);
    });

    test('offline, the step is not shown', () async {
      final cubit = await loaded(methods: apple);
      when(() => fake.connectivity(any())).thenAnswer(
        (_) async => const Right(ConnectivityStatus.offline),
      );

      cubit.passwordChanged('right');
      await cubit.submitPassword();

      expect(cubit.state.appleStep, isFalse);
      expect(cubit.state.error, DeleteAccountError.offline);
    });

    test('Continue with Apple sends the password and the Apple proof, and '
        'ends in success', () async {
      final cubit = await loaded(methods: apple);
      cubit.passwordChanged('right');
      await cubit.submitPassword();

      await cubit.continueWithProvider();

      verifySentOnce(const DeleteAccountParams.passwordAndApple('right'));
      expect(cubit.state.isDeleted, isTrue);
    });

    test('a wrong password goes back to the password with AD.4', () async {
      final cubit = await loaded(methods: apple);
      cubit.passwordChanged('nope');
      await cubit.submitPassword();
      answer(const Right(DeleteAccountWrongPassword()));

      await cubit.continueWithProvider();

      expect(cubit.state.appleStep, isFalse);
      expect(cubit.state.error, DeleteAccountError.wrongPassword);
      expect(cubit.state.password.value, isEmpty);
    });

    test(
      'a closed Apple sheet stays on the step, with nothing shown',
      () async {
        final cubit = await loaded(methods: apple);
        cubit.passwordChanged('right');
        await cubit.submitPassword();
        answer(const Right(DeleteAccountCancelled()));

        await cubit.continueWithProvider();

        expect(cubit.state.appleStep, isTrue);
        expect(cubit.state.error, isNull);
        expect(cubit.state.status, FormzSubmissionStatus.initial);
      },
    );

    test('Continue with Apple does nothing before the password step', () async {
      final cubit = await loaded(methods: apple);

      await cubit.continueWithProvider();

      verifyNothingSent();
    });
  });

  group('with a provider (AD.5)', () {
    const google = SignInMethods(password: false, google: true);

    test(
      "Continue signs in with the account's provider and deletes",
      () async {
        final cubit = await loaded(methods: google);

        await cubit.continueWithProvider();

        verifySentOnce(
          const DeleteAccountParams.provider(SocialProvider.google),
        );
        expect(cubit.state.isDeleted, isTrue);
      },
    );

    test('the password action does nothing in this mode', () async {
      final cubit = await loaded(methods: google);

      cubit.passwordChanged('x');
      await cubit.submitPassword();

      verifyNothingSent();
    });

    test('a closed sheet does nothing and stays', () async {
      final cubit = await loaded(methods: google);
      answer(const Right(DeleteAccountCancelled()));

      await cubit.continueWithProvider();

      expect(cubit.state.status, FormzSubmissionStatus.initial);
      expect(cubit.state.error, isNull);
    });

    test('a different account shows its message and stays (US4 5a)', () async {
      final cubit = await loaded(methods: google);
      answer(const Right(DeleteAccountWrongAccount()));

      await cubit.continueWithProvider();

      expect(cubit.state.error, DeleteAccountError.wrongAccount);
      expect(cubit.state.status, FormzSubmissionStatus.failure);
    });

    for (final (reason, error) in const [
      (SocialSignInFailure.otherAccountExists, DeleteAccountError.wrongAccount),
      (SocialSignInFailure.network, DeleteAccountError.failed),
      (SocialSignInFailure.unavailable, DeleteAccountError.failed),
      (SocialSignInFailure.unknown, DeleteAccountError.failed),
    ]) {
      test('a sheet that fails ($reason) → $error', () async {
        final cubit = await loaded(methods: google);
        answer(Right(DeleteAccountProviderFailed(reason)));

        await cubit.continueWithProvider();

        expect(cubit.state.error, error);
      });
    }

    test('a server failure is AD.7, and Continue tries again', () async {
      final cubit = await loaded(methods: google);
      answer(const Left(Failure.server(statusCode: 500)));
      await cubit.continueWithProvider();
      expect(cubit.state.error, DeleteAccountError.failed);

      answer(const Right(DeleteAccountDone()));
      await cubit.continueWithProvider();

      expect(cubit.state.isDeleted, isTrue);
    });

    test('offline: nothing is asked or sent', () async {
      final cubit = await loaded(methods: google);
      when(() => fake.connectivity(any())).thenAnswer(
        (_) async => const Right(ConnectivityStatus.offline),
      );

      await cubit.continueWithProvider();

      expect(cubit.state.error, DeleteAccountError.offline);
      verifyNothingSent();
    });

    test('no wait is read for a provider account', () async {
      await loaded(methods: google);

      verifyNever(() => fake.getAttempts(any()));
    });

    test('a second tap while the sheet is open is ignored', () async {
      final cubit = await loaded(methods: google);
      final gate = Completer<Either<Failure, DeleteAccountResult>>();
      when(() => fake.deleteAccount(any())).thenAnswer((_) => gate.future);

      final first = cubit.continueWithProvider();
      await pumpEventQueue();
      await cubit.continueWithProvider();
      gate.complete(const Right(DeleteAccountDone()));
      await first;

      verify(() => fake.deleteAccount(any())).called(1);
    });
  });
}
