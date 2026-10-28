import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_signed_in_student_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

void main() {
  late MockAuthRepository auth;

  setUp(() => auth = MockAuthRepository());

  test('returns the signed-in student', () async {
    when(auth.currentStudent).thenAnswer((_) async => sampleStudent);

    expect(
      await GetSignedInStudentUseCase(auth)(const NoParams()),
      const Right<Failure, Student?>(sampleStudent),
    );
  });

  test('returns null without a session', () async {
    when(auth.currentStudent).thenAnswer((_) async => null);

    expect(
      await GetSignedInStudentUseCase(auth)(const NoParams()),
      const Right<Failure, Student?>(null),
    );
  });
}
