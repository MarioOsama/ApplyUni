import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('signs out and returns Right(unit)', () async {
    final auth = MockAuthRepository();
    when(auth.signOut).thenAnswer((_) async {});

    expect(
      await SignOutUseCase(auth)(const NoParams()),
      const Right<Failure, Unit>(unit),
    );
    verify(auth.signOut).called(1);
  });
}
