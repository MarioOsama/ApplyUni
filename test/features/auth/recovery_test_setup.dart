import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_ticker.dart';
import '../../helpers/mocks.dart';
import 'auth_samples.dart';

/// Mocked use cases behind real [PasswordRecoveryBloc]s, for page and route
/// tests of the reset flow.
///
/// By default a code request answers `CodeSent`, a code check
/// `CodeAccepted`, a reset `PasswordResetAndSignedIn(sampleSession)`, and
/// the device is online; restub any in a test. Every
/// bloc made is kept in [blocs], so a route test can check the steps share
/// one.
final class FakeRecovery {
  /// Creates the mocks with their default answers.
  FakeRecovery() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RequestCodeParams(email: 'x@example.com'));
    registerFallbackValue(
      const VerifyCodeParams(email: 'x@example.com', code: '000000'),
    );
    registerFallbackValue(
      const ResetPasswordParams(
        email: 'x@example.com',
        code: '000000',
        newPassword: 'x',
      ),
    );
    when(
      () => requestCode(any()),
    ).thenAnswer((_) async => const Right(CodeSent()));
    when(
      () => verifyCode(any()),
    ).thenAnswer((_) async => const Right(CodeAccepted()));
    when(
      () => resetPassword(any()),
    ).thenAnswer((_) async => Right(PasswordResetAndSignedIn(sampleSession)));
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
  }

  /// The code request.
  final MockRequestResetCodeUseCase requestCode = MockRequestResetCodeUseCase();

  /// The code check.
  final MockVerifyResetCodeUseCase verifyCode = MockVerifyResetCodeUseCase();

  /// The reset.
  final MockResetPasswordUseCase resetPassword = MockResetPasswordUseCase();

  /// The connectivity check.
  final MockGetConnectivityStatusUseCase connectivity =
      MockGetConnectivityStatusUseCase();

  /// The countdown's ticker; ticks only when a test asks.
  final FakeTicker ticker = FakeTicker();

  /// Every bloc [bloc] made, oldest first.
  final List<PasswordRecoveryBloc> blocs = [];

  /// A new bloc over the mocks, reading [now] (the real clock by default).
  PasswordRecoveryBloc bloc(
    RecoveryMode mode,
    String? email, {
    DateTime Function()? now,
  }) {
    final made = PasswordRecoveryBloc(
      mode: mode,
      email: email,
      requestCode: requestCode,
      verifyCode: verifyCode,
      resetPassword: resetPassword,
      getConnectivity: connectivity,
      ticker: ticker,
      now: now ?? DateTime.now,
    );
    blocs.add(made);
    return made;
  }
}

/// Registers a [PasswordRecoveryBloc] factory in [sl] over a
/// [FakeRecovery], and removes it when the test ends.
///
/// The flow's shell route creates its bloc from the service locator, so
/// any test that opens the reset flow needs one.
FakeRecovery registerFakeRecovery(GetIt sl) {
  final fake = FakeRecovery();
  sl.registerFactoryParam<PasswordRecoveryBloc, RecoveryMode, String?>(
    fake.bloc,
  );
  addTearDown(() => sl.unregister<PasswordRecoveryBloc>());
  return fake;
}
