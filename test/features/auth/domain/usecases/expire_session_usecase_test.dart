import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/expire_session_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('expires the session, clears the change-password count and returns '
      'Right(unit)', () async {
    final auth = MockAuthRepository();
    final preferences = MockAuthPreferencesRepository();
    when(auth.expireSession).thenAnswer((_) async {});
    when(preferences.clearChangeAttempts).thenAnswer((_) async {});

    expect(
      await ExpireSessionUseCase(auth, preferences)(const NoParams()),
      const Right<Failure, Unit>(unit),
    );
    verify(auth.expireSession).called(1);
    // Spec 004 research R9: the next student never inherits the wait.
    verify(preferences.clearChangeAttempts).called(1);
    verifyNever(preferences.clearAttempts);
  });
}
