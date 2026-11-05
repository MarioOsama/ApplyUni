import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_change_password_attempts_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('returns the stored change-password attempts', () async {
    final preferences = MockAuthPreferencesRepository();
    const attempts = ChangePasswordAttempts(failures: 3);
    when(preferences.readChangeAttempts).thenAnswer((_) async => attempts);

    expect(
      await GetChangePasswordAttemptsUseCase(preferences)(const NoParams()),
      const Right<Failure, ChangePasswordAttempts>(attempts),
    );
    verify(preferences.readChangeAttempts).called(1);
    verifyNever(preferences.readAttempts);
  });
}
