import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

/// FR-024a: a wrong current password counts one failure, a change clears
/// the count, and nothing else touches it.
void main() {
  const params = ChangePasswordParams(
    currentPassword: 'Old-Pa55word',
    newPassword: 'N3w-Pa55word',
  );
  final now = DateTime.utc(2026, 10, 28, 12);

  late MockAuthRepository auth;
  late MockAuthPreferencesRepository preferences;
  late ChangePasswordUseCase change;

  setUp(() {
    auth = MockAuthRepository();
    preferences = MockAuthPreferencesRepository();
    change = ChangePasswordUseCase(auth, preferences, now: () => now);
    when(preferences.clearChangeAttempts).thenAnswer((_) async {});
    when(
      () => preferences.recordChangeFailure(any()),
    ).thenAnswer((_) async => const ChangePasswordAttempts(failures: 1));
  });

  void answer(Either<Failure, ChangePasswordOutcome> result) => when(
    () => auth.changePassword(params),
  ).thenAnswer((_) async => result);

  test('PasswordChanged → clears the change-password count', () async {
    const result = Right<Failure, ChangePasswordOutcome>(PasswordChanged());
    answer(result);

    expect(await change(params), result);
    verify(preferences.clearChangeAttempts).called(1);
    verifyNever(() => preferences.recordChangeFailure(any()));
  });

  test('WrongCurrentPassword → records one failure at now', () async {
    const result = Right<Failure, ChangePasswordOutcome>(
      WrongCurrentPassword(),
    );
    answer(result);

    expect(await change(params), result);
    verify(() => preferences.recordChangeFailure(now)).called(1);
    verifyNever(preferences.clearChangeAttempts);
  });

  for (final failure in const [
    Failure.network(),
    Failure.timeout(),
    Failure.server(statusCode: 500),
    Failure.server(statusCode: 429),
    Failure.unauthorized(),
    Failure.validation(
      fieldErrors: {
        'NewPassword': ['Passwords must …'],
      },
    ),
  ]) {
    test('$failure → passed through, records nothing', () async {
      final result = Left<Failure, ChangePasswordOutcome>(failure);
      answer(result);

      expect(await change(params), result);
      verifyZeroInteractions(preferences);
    });
  }

  test('never touches the sign-in count', () async {
    answer(const Right(WrongCurrentPassword()));
    await change(params);
    answer(const Right(PasswordChanged()));
    await change(params);

    verifyNever(() => preferences.recordFailure(any()));
    verifyNever(preferences.clearAttempts);
  });
}
