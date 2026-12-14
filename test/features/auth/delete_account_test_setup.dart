import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_ticker.dart';
import '../../helpers/mocks.dart';

/// Mocked use cases behind real [DeleteAccountCubit]s (spec 009, US4), for
/// route and page tests.
///
/// By default the account has a password and no provider, a deletion
/// answers `DeleteAccountDone`, there is no wait, and the device is online;
/// restub any in a test.
final class FakeDeleteAccount {
  /// Creates the mocks with their default answers.
  FakeDeleteAccount({
    SignInMethods methods = const SignInMethods(),
    List<SocialProvider> available = const [
      SocialProvider.google,
      SocialProvider.apple,
    ],
  }) {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const DeleteAccountParams.password('x'));
    when(() => deleteAccount.available).thenReturn(available);
    when(
      () => deleteAccount(any()),
    ).thenAnswer((_) async => const Right(DeleteAccountDone()));
    when(() => getMethods(any())).thenAnswer((_) async => Right(methods));
    when(
      () => getAttempts(any()),
    ).thenAnswer((_) async => const Right(ChangePasswordAttempts.none));
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
  }

  /// The deletion.
  final MockDeleteAccountUseCase deleteAccount = MockDeleteAccountUseCase();

  /// The sign-in methods reader.
  final MockGetSignInMethodsUseCase getMethods = MockGetSignInMethodsUseCase();

  /// The wait's reader.
  final MockGetChangePasswordAttemptsUseCase getAttempts =
      MockGetChangePasswordAttemptsUseCase();

  /// The connectivity check.
  final MockGetConnectivityStatusUseCase connectivity =
      MockGetConnectivityStatusUseCase();

  /// The countdown's ticker; ticks only when a test asks.
  final FakeTicker ticker = FakeTicker();

  /// The clock the cubit measures its wait with.
  DateTime Function() now = DateTime.now;

  /// A new cubit over the mocks.
  DeleteAccountCubit cubit() => DeleteAccountCubit(
    deleteAccount: deleteAccount,
    getMethods: getMethods,
    getAttempts: getAttempts,
    getConnectivity: connectivity,
    ticker: ticker,
    now: () => now(),
  );
}

/// Registers a [DeleteAccountCubit] factory in [sl] over a
/// [FakeDeleteAccount], and removes it when the test ends.
FakeDeleteAccount registerFakeDeleteAccount(
  GetIt sl, {
  SignInMethods methods = const SignInMethods(),
  List<SocialProvider> available = const [
    SocialProvider.google,
    SocialProvider.apple,
  ],
}) {
  final fake = FakeDeleteAccount(methods: methods, available: available);
  sl.registerFactory<DeleteAccountCubit>(fake.cubit);
  addTearDown(() async {
    if (sl.isRegistered<DeleteAccountCubit>()) {
      await sl.unregister<DeleteAccountCubit>();
    }
  });
  return fake;
}
