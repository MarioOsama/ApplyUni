import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/change_password_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_ticker.dart';
import '../../helpers/mocks.dart';

/// Mocked use cases behind real [ChangePasswordCubit]s, for route tests of
/// Change password.
///
/// By default a change answers `PasswordChanged`, there is no wait, and the
/// device is online; restub any in a test.
final class FakeChangePassword {
  /// Creates the mocks with their default answers.
  FakeChangePassword() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const ChangePasswordParams(currentPassword: 'x', newPassword: 'y'),
    );
    when(
      () => changePassword(any()),
    ).thenAnswer((_) async => const Right(PasswordChanged()));
    when(
      () => getAttempts(any()),
    ).thenAnswer((_) async => const Right(ChangePasswordAttempts.none));
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
  }

  /// The change.
  final MockChangePasswordUseCase changePassword = MockChangePasswordUseCase();

  /// The wait's reader.
  final MockGetChangePasswordAttemptsUseCase getAttempts =
      MockGetChangePasswordAttemptsUseCase();

  /// The connectivity check.
  final MockGetConnectivityStatusUseCase connectivity =
      MockGetConnectivityStatusUseCase();

  /// The countdown's ticker; ticks only when a test asks.
  final FakeTicker ticker = FakeTicker();

  /// A new cubit over the mocks.
  ChangePasswordCubit cubit() => ChangePasswordCubit(
    changePassword: changePassword,
    getAttempts: getAttempts,
    getConnectivity: connectivity,
    ticker: ticker,
    now: DateTime.now,
  );
}

/// Registers a [ChangePasswordCubit] factory in [sl] over a
/// [FakeChangePassword], and removes it when the test ends.
FakeChangePassword registerFakeChangePassword(GetIt sl) {
  final fake = FakeChangePassword();
  sl.registerFactory<ChangePasswordCubit>(fake.cubit);
  addTearDown(() => sl.unregister<ChangePasswordCubit>());
  return fake;
}
