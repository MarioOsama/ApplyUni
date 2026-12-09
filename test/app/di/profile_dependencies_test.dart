import 'package:apply_uni_app/app/di/profile_dependencies.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_signed_in_student_usecase.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetStudent extends Mock implements GetSignedInStudentUseCase {}

class _MockGetMethods extends Mock implements GetSignInMethodsUseCase {}

class _MockWatch extends Mock implements WatchConnectivityUseCase {}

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
}
