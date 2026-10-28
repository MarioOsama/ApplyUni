import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('clears the change-password count, signs out and returns '
      'Right(unit)', () async {
    final auth = MockAuthRepository();
    final preferences = MockAuthPreferencesRepository();
    when(auth.signOut).thenAnswer((_) async {});
    when(preferences.clearChangeAttempts).thenAnswer((_) async {});

    expect(
      await SignOutUseCase(auth, preferences)(const NoParams()),
      const Right<Failure, Unit>(unit),
    );
    // The count goes with the rest of the device, before the logout
    // request (spec 004 research R9).
    verifyInOrder([preferences.clearChangeAttempts, auth.signOut]);
    verifyNever(preferences.clearAttempts);
  });
}
