import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

class _MockSocialSignInUseCase extends Mock implements SocialSignInUseCase {}

void main() {
  late _MockSocialSignInUseCase signIn;
  late MockGetConnectivityStatusUseCase getConnectivity;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const SocialSignInParams(provider: SocialProvider.google),
    );
  });

  setUp(() {
    signIn = _MockSocialSignInUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(() => signIn.available).thenReturn(const [
      SocialProvider.google,
      SocialProvider.apple,
    ]);
    when(
      () => signIn(any()),
    ).thenAnswer((_) async => ProviderSignedIn(sampleSession));
  });

  SocialSignInCubit build() =>
      SocialSignInCubit(signIn: signIn, getConnectivity: getConnectivity);

  void result(ProviderSignInResult value) =>
      when(() => signIn(any())).thenAnswer((_) async => value);

  group('signing in', () {
    blocTest<SocialSignInCubit, SocialSignInState>(
      'signed in: busy on the tapped provider, then done with the session',
      build: build,
      act: (cubit) => cubit.signIn(SocialProvider.apple),
      expect: () => [
        const SocialSignInState.inProgress(SocialProvider.apple),
        SocialSignInState.done(sampleSession),
      ],
      verify: (_) => verify(
        () => signIn(
          const SocialSignInParams(provider: SocialProvider.apple),
        ),
      ).called(1),
    );

    blocTest<SocialSignInCubit, SocialSignInState>(
      'a guest keeps the return location: it goes to the use case, and the '
      'selection is not touched here',
      build: build,
      act: (cubit) => cubit.signIn(
        SocialProvider.google,
        returnTo: '/apply?selection=1',
      ),
      expect: () => [
        const SocialSignInState.inProgress(SocialProvider.google),
        SocialSignInState.done(sampleSession),
      ],
      verify: (_) => verify(
        () => signIn(
          const SocialSignInParams(
            provider: SocialProvider.google,
            returnTo: '/apply?selection=1',
          ),
        ),
      ).called(1),
    );

    blocTest<SocialSignInCubit, SocialSignInState>(
      'cancelled: back to idle, nothing for the UI to show',
      build: build,
      setUp: () => result(const ProviderCancelled()),
      act: (cubit) => cubit.signIn(SocialProvider.google),
      expect: () => [
        const SocialSignInState.inProgress(SocialProvider.google),
        const SocialSignInState.idle(),
      ],
    );

    blocTest<SocialSignInCubit, SocialSignInState>(
      'needs an account: pending on Complete your account',
      build: build,
      setUp: () => result(const ProviderNeedsAccount()),
      act: (cubit) => cubit.signIn(SocialProvider.google),
      expect: () => [
        const SocialSignInState.inProgress(SocialProvider.google),
        const SocialSignInState.pending(SocialPendingStep.completeAccount),
      ],
    );

    blocTest<SocialSignInCubit, SocialSignInState>(
      'needs a link: pending on Link account',
      build: build,
      setUp: () => result(const ProviderNeedsLink()),
      act: (cubit) => cubit.signIn(SocialProvider.google),
      expect: () => [
        const SocialSignInState.inProgress(SocialProvider.google),
        const SocialSignInState.pending(SocialPendingStep.linkAccount),
      ],
    );
  });

  group('errors', () {
    final cases = <SocialSignInFailure, SocialSignInError>{
      SocialSignInFailure.network: SocialSignInError.offline,
      SocialSignInFailure.studentsOnly: SocialSignInError.studentsOnly,
      SocialSignInFailure.refused: SocialSignInError.failed,
      SocialSignInFailure.timeout: SocialSignInError.failed,
      SocialSignInFailure.unavailable: SocialSignInError.failed,
      SocialSignInFailure.server: SocialSignInError.failed,
      SocialSignInFailure.unknown: SocialSignInError.failed,
    };
    for (final MapEntry(key: failure, value: error) in cases.entries) {
      blocTest<SocialSignInCubit, SocialSignInState>(
        '${failure.name} shows ${error.name} for the tapped provider',
        build: build,
        setUp: () => result(ProviderFailed(failure)),
        act: (cubit) => cubit.signIn(SocialProvider.apple),
        expect: () => [
          const SocialSignInState.inProgress(SocialProvider.apple),
          SocialSignInState.error(error, provider: SocialProvider.apple),
        ],
      );
    }

    blocTest<SocialSignInCubit, SocialSignInState>(
      'another account exists: names the other method when this phone '
      'offers it',
      build: build,
      setUp: () => result(
        const ProviderFailed(SocialSignInFailure.otherAccountExists),
      ),
      act: (cubit) => cubit.signIn(SocialProvider.apple),
      expect: () => [
        const SocialSignInState.inProgress(SocialProvider.apple),
        const SocialSignInState.error(
          SocialSignInError.otherAccountExists,
          provider: SocialProvider.apple,
          otherMethod: SocialProvider.google,
        ),
      ],
    );

    blocTest<SocialSignInCubit, SocialSignInState>(
      'another account exists on Android: Apple is not offered, so no '
      'method is named',
      build: build,
      setUp: () {
        when(() => signIn.available).thenReturn(const [SocialProvider.google]);
        result(const ProviderFailed(SocialSignInFailure.otherAccountExists));
      },
      act: (cubit) => cubit.signIn(SocialProvider.google),
      expect: () => [
        const SocialSignInState.inProgress(SocialProvider.google),
        const SocialSignInState.error(
          SocialSignInError.otherAccountExists,
          provider: SocialProvider.google,
        ),
      ],
    );

    blocTest<SocialSignInCubit, SocialSignInState>(
      'after an error a new tap starts a new flow',
      build: build,
      setUp: () => result(const ProviderFailed(SocialSignInFailure.refused)),
      act: (cubit) async {
        await cubit.signIn(SocialProvider.google);
        result(ProviderSignedIn(sampleSession));
        await cubit.signIn(SocialProvider.google);
      },
      expect: () => [
        const SocialSignInState.inProgress(SocialProvider.google),
        const SocialSignInState.error(
          SocialSignInError.failed,
          provider: SocialProvider.google,
        ),
        const SocialSignInState.inProgress(SocialProvider.google),
        SocialSignInState.done(sampleSession),
      ],
    );
  });

  group('offline', () {
    blocTest<SocialSignInCubit, SocialSignInState>(
      'is disabled, and nothing is started',
      build: build,
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline)),
      act: (cubit) => cubit.signIn(SocialProvider.google),
      expect: () => [const SocialSignInState.disabled()],
      verify: (_) => verifyNever(() => signIn(any())),
    );

    blocTest<SocialSignInCubit, SocialSignInState>(
      'a later tap checks again, and goes on once online',
      build: build,
      setUp: () {
        var calls = 0;
        when(() => getConnectivity(any())).thenAnswer(
          (_) async => Right(
            calls++ == 0
                ? ConnectivityStatus.offline
                : ConnectivityStatus.online,
          ),
        );
      },
      act: (cubit) async {
        await cubit.signIn(SocialProvider.google);
        await cubit.signIn(SocialProvider.google);
      },
      expect: () => [
        const SocialSignInState.disabled(),
        const SocialSignInState.inProgress(SocialProvider.google),
        SocialSignInState.done(sampleSession),
      ],
    );

    blocTest<SocialSignInCubit, SocialSignInState>(
      'an unreadable status is not offline: the request decides',
      build: build,
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown())),
      act: (cubit) => cubit.signIn(SocialProvider.google),
      expect: () => [
        const SocialSignInState.inProgress(SocialProvider.google),
        SocialSignInState.done(sampleSession),
      ],
    );
  });

  group('one flow at a time', () {
    blocTest<SocialSignInCubit, SocialSignInState>(
      'a second tap in the same frame is ignored',
      build: build,
      act: (cubit) {
        unawaited(cubit.signIn(SocialProvider.google));
        return cubit.signIn(SocialProvider.apple);
      },
      expect: () => [
        const SocialSignInState.inProgress(SocialProvider.google),
        SocialSignInState.done(sampleSession),
      ],
      verify: (_) => verify(() => signIn(any())).called(1),
    );

    blocTest<SocialSignInCubit, SocialSignInState>(
      'a tap while the sheet is open is ignored',
      build: build,
      setUp: () {
        final open = Completer<ProviderSignInResult>();
        when(() => signIn(any())).thenAnswer((_) => open.future);
        addTearDown(() => open.complete(const ProviderCancelled()));
      },
      act: (cubit) async {
        unawaited(cubit.signIn(SocialProvider.google));
        await pumpEventQueue();
        await cubit.signIn(SocialProvider.apple);
      },
      expect: () => [const SocialSignInState.inProgress(SocialProvider.google)],
      verify: (_) => verify(() => signIn(any())).called(1),
    );

    blocTest<SocialSignInCubit, SocialSignInState>(
      'a closed cubit emits nothing after the sign-in returns',
      build: build,
      setUp: () {
        final open = Completer<ProviderSignInResult>();
        when(() => signIn(any())).thenAnswer((_) => open.future);
        addTearDown(() => open.complete(ProviderSignedIn(sampleSession)));
      },
      act: (cubit) async {
        unawaited(cubit.signIn(SocialProvider.google));
        await pumpEventQueue();
        await cubit.close();
      },
      expect: () => [const SocialSignInState.inProgress(SocialProvider.google)],
    );
  });

  group('reset and extras', () {
    blocTest<SocialSignInCubit, SocialSignInState>(
      'reset returns to idle',
      build: build,
      seed: () => const SocialSignInState.error(
        SocialSignInError.failed,
        provider: SocialProvider.google,
      ),
      act: (cubit) => cubit.reset(),
      expect: () => [const SocialSignInState.idle()],
    );

    test('available comes from the use case', () {
      expect(build().available, const [
        SocialProvider.google,
        SocialProvider.apple,
      ]);
    });

    test('toString hides the session', () {
      final text = SocialSignInState.done(sampleSession).toString();
      expect(text, isNot(contains(sampleSession.token)));
      expect(text, isNot(contains('student@example.com')));
    });
  });
}
