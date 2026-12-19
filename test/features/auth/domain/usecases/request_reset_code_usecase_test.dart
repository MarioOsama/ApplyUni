import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/request_reset_code_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  const params = RequestCodeParams(email: 'student@example.com');

  for (final result in <Either<Failure, RequestCodeOutcome>>[
    const Right(CodeSent()),
    const Right(CodeSentUnconfirmed()),
    const Right(ResendTooSoon(42)),
    const Left(Failure.network()),
  ]) {
    test('passes $result through', () async {
      final auth = MockAuthRepository();
      when(() => auth.requestResetCode(params)).thenAnswer((_) async => result);

      expect(await RequestResetCodeUseCase(auth)(params), result);
      verify(() => auth.requestResetCode(params)).called(1);
    });
  }
}
