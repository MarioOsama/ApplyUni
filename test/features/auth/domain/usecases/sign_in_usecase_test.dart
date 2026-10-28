import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

void main() {
  late MockAuthRepository auth;
  late MockAuthPreferencesRepository preferences;
  late SignInUseCase signIn;
  final now = DateTime.utc(2026, 10, 26, 12);

  setUp(() {
    auth = MockAuthRepository();
    preferences = MockAuthPreferencesRepository();
    signIn = SignInUseCase(auth, preferences, now: () => now);
    when(preferences.leaveGuestMode).thenAnswer((_) async {});
    when(preferences.clearAttempts).thenAnswer((_) async {});
    when(
      () => preferences.recordFailure(any()),
    ).thenAnswer((_) async => const SignInAttempts(failures: 1));
  });

  void answer(Either<Failure, SignInOutcome> result) => when(
    () => auth.signIn(sampleSignIn),
  ).thenAnswer((_) async => result);

  test('SignedIn → leaves guest mode, clears the attempts', () async {
    final result = Right<Failure, SignInOutcome>(SignedIn(sampleSession));
    answer(result);

    expect(await signIn(sampleSignIn), result);
    verify(preferences.leaveGuestMode).called(1);
    verify(preferences.clearAttempts).called(1);
    verifyNever(() => preferences.recordFailure(any()));
  });

  test('InvalidCredentials → records one failure at now', () async {
    const result = Right<Failure, SignInOutcome>(InvalidCredentials());
    answer(result);

    expect(await signIn(sampleSignIn), result);
    verify(() => preferences.recordFailure(now)).called(1);
    verifyNever(preferences.leaveGuestMode);
    verifyNever(preferences.clearAttempts);
  });

  test('TooManyAttempts → no attempt state changes', () async {
    const result = Right<Failure, SignInOutcome>(TooManyAttempts());
    answer(result);

    expect(await signIn(sampleSignIn), result);
    verifyZeroInteractions(preferences);
  });

  test('a Failure → passed through, no attempt state changes', () async {
    const result = Left<Failure, SignInOutcome>(Failure.network());
    answer(result);

    expect(await signIn(sampleSignIn), result);
    verifyZeroInteractions(preferences);
  });
}
