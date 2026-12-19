import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import 'auth_samples.dart';
import 'presentation/pages/social_page_stub.dart';

/// Mocked use cases behind a real [SignInCubit], for page and route tests.
///
/// By default the sign-in answers `SignedIn(sampleSession)`, there is no
/// wait and the device is online; restub any of them in a test.
final class FakeSignIn {
  /// Creates the mocks with their default answers.
  FakeSignIn() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(sampleSignIn);
    when(
      () => signIn(any()),
    ).thenAnswer((_) async => Right(SignedIn(sampleSession)));
    when(
      () => attempts(any()),
    ).thenAnswer((_) async => const Right(SignInAttempts.none));
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
  }

  /// The sign-in.
  final MockSignInUseCase signIn = MockSignInUseCase();

  /// The attempt count.
  final MockGetSignInAttemptsUseCase attempts = MockGetSignInAttemptsUseCase();

  /// The connectivity check.
  final MockGetConnectivityStatusUseCase connectivity =
      MockGetConnectivityStatusUseCase();

  /// A new cubit over the mocks, reading [now] (the real clock by default).
  SignInCubit cubit({DateTime Function()? now}) => SignInCubit(
    signIn: signIn,
    getAttempts: attempts,
    getConnectivity: connectivity,
    now: now ?? DateTime.now,
  );
}

/// Registers a [SignInCubit] factory in [sl] over a [FakeSignIn], and
/// removes it when the test ends.
///
/// The Sign in route creates its cubit from the service locator, so any
/// test that lands on Sign in needs one. So do the provider buttons of
/// Sign in, Create account and Welcome: a quiet [SocialSignInCubit] (idle,
/// both providers) is registered with it.
FakeSignIn registerFakeSignIn(GetIt sl) {
  final fake = FakeSignIn();
  sl.registerFactory<SignInCubit>(fake.cubit);
  addTearDown(() => sl.unregister<SignInCubit>());
  registerQuietSocialSignIn(sl);
  return fake;
}

/// Registers a [SocialSignInCubit] factory in [sl] that stays idle and
/// offers both providers, and removes it when the test ends.
void registerQuietSocialSignIn(GetIt sl) {
  if (sl.isRegistered<SocialSignInCubit>()) return;
  sl.registerFactory<SocialSignInCubit>(stubSocialCubit);
  addTearDown(() => sl.unregister<SocialSignInCubit>());
}
