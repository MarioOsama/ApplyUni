import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_signed_in_student_usecase.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../auth/auth_samples.dart';

class _MockGetStudent extends Mock implements GetSignedInStudentUseCase {}

class _MockGetMethods extends Mock implements GetSignInMethodsUseCase {}

class _MockWatch extends Mock implements WatchConnectivityUseCase {}

/// The profile cubit (spec 009 T045): the student and the known methods from
/// the phone, plus the offline flag. No network call.
void main() {
  late _MockGetStudent getStudent;
  late _MockGetMethods getMethods;
  late _MockWatch watch;
  late StreamController<ConnectivityStatus> connectivity;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    getStudent = _MockGetStudent();
    getMethods = _MockGetMethods();
    watch = _MockWatch();
    connectivity = StreamController<ConnectivityStatus>();
    // Not awaited: closing a stream nobody listened to never completes.
    addTearDown(() => unawaited(connectivity.close()));
    when(() => watch(any())).thenAnswer((_) => connectivity.stream);
  });

  ProfileCubit cubit() => ProfileCubit(
    getStudent: getStudent,
    getMethods: getMethods,
    watchConnectivity: watch,
  );

  void answer(Student? student, SignInMethods? methods) {
    when(() => getStudent(any())).thenAnswer((_) async => Right(student));
    when(() => getMethods(any())).thenAnswer((_) async => Right(methods));
  }

  test('starts loading', () {
    expect(cubit().state, const ProfileState.loading());
  });

  blocTest<ProfileCubit, ProfileState>(
    'a password account: ready with the student and the password method',
    setUp: () => answer(sampleStudent, const SignInMethods()),
    build: cubit,
    act: (cubit) => cubit.load(),
    expect: () => [
      const ProfileState.ready(
        student: sampleStudent,
        methods: SignInMethods(),
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'a provider-only account: no password method, its provider known',
    setUp: () => answer(
      const Student(
        firstName: 'Layla',
        lastName: 'Al-Sayed',
        email: 'x7k2q9mt4p@privaterelay.appleid.com',
        phoneNumber: '+201001234567',
        userId: 'u1',
        hasPassword: false,
      ),
      const SignInMethods(password: false, apple: true),
    ),
    build: cubit,
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      final state = cubit.state as ProfileReady;
      expect(state.methods.password, isFalse);
      expect(state.methods.apple, isTrue);
      expect(state.student.hasPassword, isFalse);
    },
  );

  blocTest<ProfileCubit, ProfileState>(
    'a session saved before spec 009: a password account with no phone',
    setUp: () => answer(
      const Student(
        firstName: 'Old',
        lastName: 'Session',
        email: 'old@example.com',
      ),
      const SignInMethods(),
    ),
    build: cubit,
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      final state = cubit.state as ProfileReady;
      expect(state.student.hasPassword, isTrue);
      expect(state.student.phoneNumber, isNull);
      expect(state.methods.password, isTrue);
    },
  );

  blocTest<ProfileCubit, ProfileState>(
    'no session: noSession, and nothing is watched',
    setUp: () => answer(null, null),
    build: cubit,
    act: (cubit) => cubit.load(),
    expect: () => [const ProfileState.noSession()],
    verify: (_) => verifyNever(() => watch(any())),
  );

  blocTest<ProfileCubit, ProfileState>(
    'a failed read is treated as no session',
    setUp: () {
      when(
        () => getStudent(any()),
      ).thenAnswer((_) async => const Left(Failure.cache()));
      when(() => getMethods(any())).thenAnswer((_) async => const Right(null));
    },
    build: cubit,
    act: (cubit) => cubit.load(),
    expect: () => [const ProfileState.noSession()],
  );

  blocTest<ProfileCubit, ProfileState>(
    'offline and back: only the banner flag changes (FR-039)',
    setUp: () => answer(sampleStudent, const SignInMethods()),
    build: cubit,
    act: (cubit) async {
      await cubit.load();
      connectivity.add(ConnectivityStatus.offline);
      await Future<void>.delayed(Duration.zero);
      connectivity.add(ConnectivityStatus.online);
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => [
      const ProfileState.ready(
        student: sampleStudent,
        methods: SignInMethods(),
      ),
      const ProfileState.ready(
        student: sampleStudent,
        methods: SignInMethods(),
        offline: true,
      ),
      const ProfileState.ready(
        student: sampleStudent,
        methods: SignInMethods(),
      ),
    ],
    verify: (_) {
      // The details come from the phone: nothing is read twice.
      verify(() => getStudent(any())).called(1);
    },
  );

  blocTest<ProfileCubit, ProfileState>(
    'a connectivity error is ignored',
    setUp: () => answer(sampleStudent, const SignInMethods()),
    build: cubit,
    act: (cubit) async {
      await cubit.load();
      connectivity.addError(Exception('platform'));
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => [
      const ProfileState.ready(
        student: sampleStudent,
        methods: SignInMethods(),
      ),
    ],
  );

  test('its printed form carries no name or email (FR-062)', () async {
    answer(sampleStudent, const SignInMethods());
    final profile = cubit();
    await profile.load();

    final printed = profile.state.toString();
    expect(printed, isNot(contains('student@example.com')));
    expect(printed, isNot(contains('Test')));
    expect(printed, isNot(contains('01000000000')));
    await profile.close();
  });
}
