import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_attempts_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('returns the stored attempts', () async {
    final preferences = MockAuthPreferencesRepository();
    const attempts = SignInAttempts(failures: 3);
    when(preferences.readAttempts).thenAnswer((_) async => attempts);

    expect(
      await GetSignInAttemptsUseCase(preferences)(const NoParams()),
      const Right<Failure, SignInAttempts>(attempts),
    );
    verify(preferences.readAttempts).called(1);
  });
}
