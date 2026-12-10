import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_signed_in_student_usecase.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../features/auth/auth_samples.dart';
import 'fake_settings.dart';

class _MockGetStudent extends Mock implements GetSignedInStudentUseCase {}

class _MockGetMethods extends Mock implements GetSignInMethodsUseCase {}

class _MockWatchConnectivity extends Mock implements WatchConnectivityUseCase {}

/// A [ProfileCubit] over fixed answers: [student] (null for no session) and
/// [methods], with [connectivity] as the connectivity stream (none by
/// default). For tests that provide the cubit themselves, or
/// [registerFakeProfile].
ProfileCubit fakeProfileCubit({
  Student? student = sampleStudent,
  SignInMethods methods = const SignInMethods(),
  Stream<ConnectivityStatus> connectivity = const Stream.empty(),
}) {
  registerFallbackValue(const NoParams());
  final getStudent = _MockGetStudent();
  when(() => getStudent(any())).thenAnswer((_) async => Right(student));
  final getMethods = _MockGetMethods();
  when(
    () => getMethods(any()),
  ).thenAnswer((_) async => Right(student == null ? null : methods));
  final watch = _MockWatchConnectivity();
  when(() => watch(any())).thenAnswer((_) => connectivity);
  return ProfileCubit(
    getStudent: getStudent,
    getMethods: getMethods,
    watchConnectivity: watch,
  );
}

/// Registers a [ProfileCubit] factory in [locator] (the app's `sl` by
/// default) over [fakeProfileCubit], so a signed-in Profile (spec 009 US5)
/// builds without the auth stack. Nothing is registered when a
/// [ProfileCubit] already is.
void registerFakeProfile({
  GetIt? locator,
  Student? student = sampleStudent,
  SignInMethods methods = const SignInMethods(),
  Stream<ConnectivityStatus> Function()? connectivity,
}) {
  final l = locator ?? sl;
  // The Profile tab also builds its settings rows' cubit (spec 009 US10).
  registerFakeSettings(l);
  if (l.isRegistered<ProfileCubit>()) return;
  l.registerFactory<ProfileCubit>(
    () => fakeProfileCubit(
      student: student,
      methods: methods,
      connectivity: connectivity?.call() ?? const Stream.empty(),
    ),
  );
}
