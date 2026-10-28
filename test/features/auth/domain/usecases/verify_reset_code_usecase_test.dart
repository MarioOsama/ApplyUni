import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/verify_reset_code_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  const params = VerifyCodeParams(email: 'student@example.com', code: '000000');

  for (final result in <Either<Failure, VerifyCodeOutcome>>[
    const Right(CodeAccepted()),
    const Right(CodeInvalid()),
    const Right(CodeExpired()),
    const Right(CodeAttemptsExceeded()),
    const Left(Failure.timeout()),
  ]) {
    test('passes $result through', () async {
      final auth = MockAuthRepository();
      when(() => auth.verifyResetCode(params)).thenAnswer((_) async => result);

      expect(await VerifyResetCodeUseCase(auth)(params), result);
      verify(() => auth.verifyResetCode(params)).called(1);
    });
  }
}
