import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/check_returning_student_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

void main() {
  for (final returning in [true, false]) {
    test('passes $returning through', () async {
      final auth = MockAuthRepository();
      when(
        () => auth.isReturningStudent(sampleSession),
      ).thenAnswer((_) async => returning);

      expect(
        await CheckReturningStudentUseCase(auth)(sampleSession),
        Right<Failure, bool>(returning),
      );
      verify(() => auth.isReturningStudent(sampleSession)).called(1);
    });
  }
}
