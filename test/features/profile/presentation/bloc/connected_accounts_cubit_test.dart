import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/connect_provider.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/connect_provider_usecase.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connect_password_input.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../auth/auth_samples.dart';
import '../../connected_accounts_test_setup.dart';

/// Connected accounts (spec 009 T067): the rows, Connect, every outcome, one
/// request at a time, offline, and the wait it shares with Change password.
void main() {
  final start = DateTime.utc(2026, 12, 11, 9);
  late FakeConnectedAccounts fake;
  late DateTime now;

  setUp(() {
    now = start;
    fake = FakeConnectedAccounts()..now = () => now;
  });

  Future<ConnectedAccountsCubit> loaded({
    SignInMethods methods = const SignInMethods(),
    List<SocialProvider> available = const [
      SocialProvider.google,
      SocialProvider.apple,
    ],
  }) async {
    fake = FakeConnectedAccounts(methods: methods, available: available)
      ..now = () => now;
    final cubit = fake.cubit();
    addTearDown(cubit.close);
    await cubit.load();
    return cubit;
  }

  void answer(Either<Failure, LinkOutcome> result) =>
      when(() => fake.connectUseCase(any())).thenAnswer((_) async => result);

  ConnectProviderParams paramsOf(String password) => ConnectProviderParams(
    grant: const ConnectGrant(
      provider: SocialProvider.google,
      idToken: FakeConnectedAccounts.grantToken,
      providerEmail: 'layla@gmail.com',
    ),
    password: password,
  );

  Future<ConnectedAccountsCubit> atPasswordStep({
    SocialProvider provider = SocialProvider.google,
  }) async {
    final cubit = await loaded();
    await cubit.connect(provider);
    expect(cubit.state.step, ConnectStep.password);
    return cubit;
  }

  group('the rows', () {
    test("read the phone's record and what the phone offers", () async {
      final cubit = await loaded(
        methods: const SignInMethods(google: true),
        available: const [SocialProvider.google],
      );

      expect(cubit.state.methods, const SignInMethods(google: true));
      expect(cubit.state.offered, const [SocialProvider.google]);
      expect(cubit.state.canConnect, isTrue);
      expect(cubit.state.step, ConnectStep.idle);
    });

    test('a provider-only account is offered no Connect (FR-042)', () async {
      final cubit = await loaded(
        methods: const SignInMethods(password: false, google: true),
      );

      expect(cubit.state.canConnect, isFalse);
      await cubit.connect(SocialProvider.apple);

      expect(cubit.state.step, ConnectStep.idle);
      verifyNever(() => fake.start(any()));
    });

    test('no session leaves the rows unread', () async {
      fake = FakeConnectedAccounts();
      when(
        () => fake.getMethods(any()),
      ).thenAnswer((_) async => const Right(null));
      final cubit = fake.cubit();
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state.methods, isNull);
      expect(cubit.state.canConnect, isFalse);
    });

    test('a printed state carries no email, token or password', () async {
      final cubit = await atPasswordStep();
      cubit.passwordChanged('s3cret pass');

      final printed = cubit.state.toString();

      expect(printed, isNot(contains('s3cret')));
      expect(printed, isNot(contains(FakeConnectedAccounts.grantToken)));
      expect(printed, isNot(contains('layla')));
    });
  });

  group('Connect', () {
    test('opens the provider, then asks for the password (ST.5)', () async {
      final cubit = await loaded();
      final steps = <ConnectStep>[];
      final sub = cubit.stream.listen((s) => steps.add(s.step));
      addTearDown(sub.cancel);

      await cubit.connect(SocialProvider.apple);

      expect(steps, [ConnectStep.signingIn, ConnectStep.password]);
      expect(cubit.state.provider, SocialProvider.apple);
      expect(cubit.state.sheetOpen, isTrue);
      verify(() => fake.start(SocialProvider.apple)).called(1);
      verifyNever(() => fake.connectUseCase(any()));
    });

    test('a closed provider sheet does nothing and shows nothing', () async {
      final cubit = await loaded();
      when(
        () => fake.start(any()),
      ).thenAnswer((_) async => const ConnectStartCancelled());

      await cubit.connect(SocialProvider.google);

      expect(cubit.state.step, ConnectStep.idle);
      expect(cubit.state.notice, isNull);
      verifyNever(() => fake.connectUseCase(any()));
    });

    test('a provider that fails shows the general notice', () async {
      final cubit = await loaded();
      when(() => fake.start(any())).thenAnswer(
        (_) async =>
            const ConnectStartFailed(SocialSignInFailure.otherAccountExists),
      );

      await cubit.connect(SocialProvider.google);

      expect(cubit.state.step, ConnectStep.idle);
      expect(cubit.state.notice, ConnectedAccountsNotice.failed);
      expect(cubit.state.provider, SocialProvider.google);
    });

    test('offline: nothing is opened, and the notice says so (ST.8)', () async {
      final cubit = await loaded();
      when(() => fake.connectivity(any())).thenAnswer(
        (_) async => const Right(ConnectivityStatus.offline),
      );

      await cubit.connect(SocialProvider.google);

      expect(cubit.state.notice, ConnectedAccountsNotice.offline);
      expect(cubit.state.step, ConnectStep.idle);
      verifyNever(() => fake.start(any()));
    });

    test('an unreadable connectivity is not offline', () async {
      final cubit = await loaded();
      when(
        () => fake.connectivity(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown()));

      await cubit.connect(SocialProvider.google);

      expect(cubit.state.step, ConnectStep.password);
    });

    test(
      "a second tap while the provider's sheet is open opens nothing",
      () async {
        final cubit = await loaded();
        final gate = Completer<ConnectStartResult>();
        when(() => fake.start(any())).thenAnswer((_) => gate.future);

        final first = cubit.connect(SocialProvider.google);
        await cubit.connect(SocialProvider.apple);
        gate.complete(const ConnectStartCancelled());
        await first;

        verify(() => fake.start(any())).called(1);
      },
    );

    test('starting again clears the last notice', () async {
      final cubit = await loaded();
      when(
        () => fake.start(any()),
      ).thenAnswer(
        (_) async => const ConnectStartFailed(SocialSignInFailure.unknown),
      );
      await cubit.connect(SocialProvider.google);
      expect(cubit.state.notice, isNotNull);
      when(() => fake.start(any())).thenAnswer(
        (_) async => const ConnectStartCancelled(),
      );

      await cubit.connect(SocialProvider.google);

      expect(cubit.state.notice, isNull);
    });
  });

  group('the password sheet', () {
    test('an empty password sends nothing and says so after a touch', () async {
      final cubit = await atPasswordStep();

      await cubit.submit();

      expect(cubit.state.passwordError, ConnectPasswordInputError.empty);
      verifyNever(() => fake.connectUseCase(any()));
    });

    test(
      'the message waits until the field was left or Connect tapped',
      () async {
        final cubit = await atPasswordStep();
        expect(cubit.state.passwordError, isNull);

        cubit.passwordLeft();

        expect(cubit.state.passwordError, ConnectPasswordInputError.empty);
      },
    );

    test('connected: Connected, the toast, the new rows and the email '
        'seen this time (ST.6)', () async {
      final cubit = await atPasswordStep();
      fake.answerMethods(const SignInMethods(google: true));
      cubit.passwordChanged(' pass word ');

      await cubit.submit();

      verify(() => fake.connectUseCase(paramsOf(' pass word '))).called(1);
      expect(cubit.state.step, ConnectStep.idle);
      expect(cubit.state.methods, const SignInMethods(google: true));
      expect(cubit.state.justConnected, SocialProvider.google);
      expect(cubit.state.emails, {SocialProvider.google: 'layla@gmail.com'});
      expect(cubit.state.notice, isNull);
      expect(cubit.state.password.value, isEmpty);

      cubit.toastShown();
      expect(cubit.state.justConnected, isNull);
    });

    test('already connected to this account turns Connected without an '
        'error (FR-043)', () async {
      final cubit = await atPasswordStep();
      fake.answerMethods(const SignInMethods(google: true));
      answer(const Right(LinkAlreadyLinked()));
      cubit.passwordChanged('pw');

      await cubit.submit();

      expect(cubit.state.methods?.google, isTrue);
      expect(cubit.state.notice, isNull);
      expect(cubit.state.sheetError, isNull);
      expect(cubit.state.step, ConnectStep.idle);
    });

    test('a wrong password keeps the sheet open, clears the field and says '
        'so', () async {
      final cubit = await atPasswordStep();
      answer(const Right(LinkWrongPassword()));
      cubit.passwordChanged('nope');

      await cubit.submit();

      expect(cubit.state.step, ConnectStep.password);
      expect(cubit.state.sheetError, ConnectSheetError.wrongPassword);
      expect(cubit.state.password.value, isEmpty);
      expect(cubit.state.passwordError, isNull);
      verifyNever(() => fake.discard());

      cubit.passwordChanged('n');
      expect(cubit.state.sheetError, isNull, reason: 'an edit clears it');
    });

    test("another account's provider ends the sheet with ST.7", () async {
      final cubit = await atPasswordStep();
      answer(const Right(LinkLinkedElsewhere()));
      cubit.passwordChanged('pw');

      await cubit.submit();

      expect(cubit.state.step, ConnectStep.idle);
      expect(cubit.state.notice, ConnectedAccountsNotice.linkedElsewhere);
      expect(cubit.state.provider, SocialProvider.google);
      expect(cubit.state.justConnected, isNull);
      expect(cubit.state.methods?.google, isFalse);
    });

    test('a refused token ends the sheet with the general notice', () async {
      final cubit = await atPasswordStep();
      answer(const Right(LinkRefused()));
      cubit.passwordChanged('pw');

      await cubit.submit();

      expect(cubit.state.step, ConnectStep.idle);
      expect(cubit.state.notice, ConnectedAccountsNotice.failed);
    });

    test(
      'a failure keeps the sheet and the typed password to try again',
      () async {
        final cubit = await atPasswordStep();
        answer(const Left(Failure.network()));
        cubit.passwordChanged('pw');

        await cubit.submit();

        expect(cubit.state.step, ConnectStep.password);
        expect(cubit.state.sheetError, ConnectSheetError.failed);
        expect(cubit.state.password.value, 'pw');

        answer(Right(LinkSignedIn(sampleSession)));
        await cubit.submit();
        expect(cubit.state.step, ConnectStep.idle);
      },
    );

    test('a 401 leaves to spec 003 and signs out of the provider', () async {
      final cubit = await atPasswordStep();
      answer(const Left(Failure.unauthorized()));
      cubit.passwordChanged('pw');

      await cubit.submit();

      expect(cubit.state.step, ConnectStep.idle);
      expect(cubit.state.notice, isNull);
      verify(() => fake.discard()).called(1);
    });

    test('offline at the send: nothing is sent, the sheet says so', () async {
      final cubit = await atPasswordStep();
      cubit.passwordChanged('pw');
      when(() => fake.connectivity(any())).thenAnswer(
        (_) async => const Right(ConnectivityStatus.offline),
      );

      await cubit.submit();

      expect(cubit.state.sheetError, ConnectSheetError.offline);
      expect(cubit.state.step, ConnectStep.password);
      verifyNever(() => fake.connectUseCase(any()));
    });

    test('one request at a time: a second Connect while it runs sends '
        'nothing', () async {
      final cubit = await atPasswordStep();
      cubit.passwordChanged('pw');
      final gate = Completer<Either<Failure, LinkOutcome>>();
      when(() => fake.connectUseCase(any())).thenAnswer((_) => gate.future);

      final first = cubit.submit();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.step, ConnectStep.connecting);
      await cubit.submit();
      await cubit.cancel();
      gate.complete(Right(LinkSignedIn(sampleSession)));
      await first;

      verify(() => fake.connectUseCase(any())).called(1);
      verifyNever(() => fake.discard());
    });

    test('Cancel links nothing and signs out of the provider', () async {
      final cubit = await atPasswordStep();
      cubit.passwordChanged('pw');

      await cubit.cancel();

      expect(cubit.state.step, ConnectStep.idle);
      expect(cubit.state.password.value, isEmpty);
      expect(cubit.state.notice, isNull);
      verify(() => fake.discard()).called(1);
      verifyNever(() => fake.connectUseCase(any()));
    });

    test(
      'closing the cubit with the sheet open signs out of the provider',
      () async {
        final cubit = await atPasswordStep();

        await cubit.close();

        verify(() => fake.discard()).called(1);
      },
    );

    test(
      'closing after a finished connection signs out nothing more',
      () async {
        final cubit = await atPasswordStep();
        cubit.passwordChanged('pw');
        await cubit.submit();

        await cubit.close();

        verifyNever(() => fake.discard());
      },
    );
  });

  group("the wait, on Change password's count", () {
    ChangePasswordAttempts waitingUntil(DateTime until) =>
        ChangePasswordAttempts(waitUntil: until);

    test('the fifth wrong password starts a 30 s countdown that blocks '
        'Connect and ends on its own', () async {
      final cubit = await atPasswordStep();
      answer(const Right(LinkWrongPassword()));
      when(() => fake.getAttempts(any())).thenAnswer(
        (_) async =>
            Right(waitingUntil(start.add(const Duration(seconds: 30)))),
      );
      cubit.passwordChanged('nope');

      await cubit.submit();

      expect(cubit.state.isWaiting, isTrue);
      expect(cubit.state.waitRemaining, const Duration(seconds: 30));
      expect(fake.ticker.intervals, [const Duration(seconds: 1)]);

      cubit.passwordChanged('again');
      await cubit.submit();
      verify(() => fake.connectUseCase(any())).called(1);

      now = start.add(const Duration(seconds: 10));
      await fake.ticker.tick();
      expect(cubit.state.waitRemaining, const Duration(seconds: 20));

      now = start.add(const Duration(seconds: 30));
      await fake.ticker.tick();
      expect(cubit.state.isWaiting, isFalse);
      expect(fake.ticker.activeListeners, 0);

      answer(Right(LinkSignedIn(sampleSession)));
      await cubit.submit();
      expect(cubit.state.step, ConnectStep.idle);
    });

    test(
      'a wait still running when the sheet opens counts down at once',
      () async {
        final cubit = await loaded();
        when(() => fake.getAttempts(any())).thenAnswer(
          (_) async =>
              Right(waitingUntil(start.add(const Duration(seconds: 12)))),
        );

        await cubit.connect(SocialProvider.google);

        expect(cubit.state.waitRemaining, const Duration(seconds: 12));
        cubit.passwordChanged('pw');
        await cubit.submit();
        verifyNever(() => fake.connectUseCase(any()));
      },
    );

    test('Cancel stops the countdown', () async {
      final cubit = await loaded();
      when(() => fake.getAttempts(any())).thenAnswer(
        (_) async =>
            Right(waitingUntil(start.add(const Duration(seconds: 12)))),
      );
      await cubit.connect(SocialProvider.google);

      await cubit.cancel();

      expect(cubit.state.isWaiting, isFalse);
      expect(fake.ticker.activeListeners, 0);
    });
  });
}
