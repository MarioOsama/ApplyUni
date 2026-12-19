import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

/// Research R3: any reset that worked leaves guest mode and clears the
/// sign-in count (FR-017, FR-019); anything else changes nothing.
void main() {
  const params = ResetPasswordParams(
    email: 'student@example.com',
    code: '000000',
    newPassword: 'N3w-Pa55word',
  );

  late MockAuthRepository auth;
  late MockAuthPreferencesRepository preferences;
  late ResetPasswordUseCase reset;

  setUp(() {
    auth = MockAuthRepository();
    preferences = MockAuthPreferencesRepository();
    reset = ResetPasswordUseCase(auth, preferences);
    when(preferences.leaveGuestMode).thenAnswer((_) async {});
    when(preferences.clearAttempts).thenAnswer((_) async {});
  });

  void answer(Either<Failure, ResetPasswordOutcome> result) => when(
    () => auth.resetPassword(params),
  ).thenAnswer((_) async => result);

  test('PasswordResetAndSignedIn → leaves guest mode, clears the sign-in '
      'attempts', () async {
    final result = Right<Failure, ResetPasswordOutcome>(
      PasswordResetAndSignedIn(sampleSession),
    );
    answer(result);

    expect(await reset(params), result);
    verify(preferences.leaveGuestMode).called(1);
    verify(preferences.clearAttempts).called(1);
  });

  test('PasswordResetButSignInFailed → the same bookkeeping: the password '
      'did change', () async {
    const result = Right<Failure, ResetPasswordOutcome>(
      PasswordResetButSignInFailed('student@example.com'),
    );
    answer(result);

    expect(await reset(params), result);
    verify(preferences.leaveGuestMode).called(1);
    verify(preferences.clearAttempts).called(1);
  });

  test('ResetCodeRejected → nothing changes', () async {
    const result = Right<Failure, ResetPasswordOutcome>(
      ResetCodeRejected(CodeExpired()),
    );
    answer(result);

    expect(await reset(params), result);
    verifyZeroInteractions(preferences);
  });

  test('a Failure → passed through, nothing changes', () async {
    const result = Left<Failure, ResetPasswordOutcome>(
      Failure.validation(
        fieldErrors: {
          'NewPassword': ['Passwords must …'],
        },
      ),
    );
    answer(result);

    expect(await reset(params), result);
    verifyZeroInteractions(preferences);
  });
}
