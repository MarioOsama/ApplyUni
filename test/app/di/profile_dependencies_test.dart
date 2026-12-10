import 'package:apply_uni_app/app/di/profile_dependencies.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/connect_provider_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_change_password_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_signed_in_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_connect_provider_usecase.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetStudent extends Mock implements GetSignedInStudentUseCase {}

class _MockGetMethods extends Mock implements GetSignInMethodsUseCase {}

class _MockWatch extends Mock implements WatchConnectivityUseCase {}

class _MockStart extends Mock implements StartConnectProviderUseCase {}

class _MockConnect extends Mock implements ConnectProviderUseCase {}

class _MockDiscard extends Mock implements DiscardSocialSignInUseCase {}

class _MockAttempts extends Mock implements GetChangePasswordAttemptsUseCase {}

class _MockConnectivity extends Mock implements GetConnectivityStatusUseCase {}

void main() {
  test('the profile cubit is a factory over the auth use cases and the '
      'connectivity watcher', () async {
    final locator = GetIt.asNewInstance();
    addTearDown(locator.reset);
    locator
      ..registerLazySingleton<GetSignedInStudentUseCase>(_MockGetStudent.new)
      ..registerLazySingleton<GetSignInMethodsUseCase>(_MockGetMethods.new)
      ..registerLazySingleton<WatchConnectivityUseCase>(_MockWatch.new);

    registerProfileDependencies(locator);

    final first = locator<ProfileCubit>();
    final second = locator<ProfileCubit>();
    expect(first, isNot(same(second)), reason: 'one per screen');
    expect(first.state, const ProfileState.loading());
    await first.close();
    await second.close();
  });

  test('Connected accounts is a factory over the auth use cases, the ticker '
      'and the clock', () async {
    final locator = GetIt.asNewInstance();
    addTearDown(locator.reset);
    locator
      ..registerLazySingleton<GetSignedInStudentUseCase>(_MockGetStudent.new)
      ..registerLazySingleton<GetSignInMethodsUseCase>(_MockGetMethods.new)
      ..registerLazySingleton<WatchConnectivityUseCase>(_MockWatch.new)
      ..registerLazySingleton<StartConnectProviderUseCase>(_MockStart.new)
      ..registerLazySingleton<ConnectProviderUseCase>(_MockConnect.new)
      ..registerLazySingleton<DiscardSocialSignInUseCase>(_MockDiscard.new)
      ..registerLazySingleton<GetChangePasswordAttemptsUseCase>(
        _MockAttempts.new,
      )
      ..registerLazySingleton<GetConnectivityStatusUseCase>(
        _MockConnectivity.new,
      )
      ..registerLazySingleton<Ticker>(PeriodicTicker.new)
      ..registerLazySingleton<DateTime Function()>(() => DateTime.now);

    registerProfileDependencies(locator);

    final first = locator<ConnectedAccountsCubit>();
    final second = locator<ConnectedAccountsCubit>();
    expect(first, isNot(same(second)), reason: 'one per screen');
    expect(first.state.step, ConnectStep.idle);
    await first.close();
    await second.close();
  });
}
