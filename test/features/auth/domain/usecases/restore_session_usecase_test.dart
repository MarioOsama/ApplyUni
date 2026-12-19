import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

void main() {
  test('returns the launch state the repository found', () async {
    final auth = MockAuthRepository();
    when(
      auth.restoreSession,
    ).thenAnswer((_) async => SignedInAtLaunch(sampleSession));

    expect(
      await RestoreSessionUseCase(auth)(const NoParams()),
      Right<Failure, LaunchState>(SignedInAtLaunch(sampleSession)),
    );
    verify(auth.restoreSession).called(1);
  });
}
