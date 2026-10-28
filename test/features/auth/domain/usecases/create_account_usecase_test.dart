import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/create_account_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

void main() {
  late MockAuthRepository auth;
  late MockAuthPreferencesRepository preferences;
  late CreateAccountUseCase createAccount;

  setUp(() {
    auth = MockAuthRepository();
    preferences = MockAuthPreferencesRepository();
    createAccount = CreateAccountUseCase(auth, preferences);
    when(preferences.leaveGuestMode).thenAnswer((_) async {});
  });

  void answer(Either<Failure, CreateAccountOutcome> result) => when(
    () => auth.createAccount(sampleCreateAccount),
  ).thenAnswer((_) async => result);

  test('AccountCreated → leaves guest mode', () async {
    final result = Right<Failure, CreateAccountOutcome>(
      AccountCreated(sampleSession),
    );
    answer(result);

    expect(await createAccount(sampleCreateAccount), result);
    verify(preferences.leaveGuestMode).called(1);
  });

  for (final result in <Either<Failure, CreateAccountOutcome>>[
    const Right(EmailAlreadyUsed()),
    const Right(CreatedButSignInFailed('student+003@example.com')),
    const Left(Failure.timeout()),
  ]) {
    test('$result → passed through, guest mode untouched', () async {
      answer(result);

      expect(await createAccount(sampleCreateAccount), result);
      verifyZeroInteractions(preferences);
    });
  }
}
