import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/known_sign_in_methods_repository.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

class _MockKnown extends Mock implements KnownSignInMethodsRepository {}

void main() {
  late MockAuthRepository auth;
  late _MockKnown known;
  late GetSignInMethodsUseCase useCase;

  setUp(() {
    auth = MockAuthRepository();
    known = _MockKnown();
    useCase = GetSignInMethodsUseCase(auth, known);
  });

  void stubKnown(Set<KnownProvider> providers) => when(
    () => known.read(sampleUserId),
  ).thenAnswer((_) async => Right(providers));

  test('password only when no provider is known', () async {
    when(auth.currentStudent).thenAnswer((_) async => sampleStudent);
    stubKnown({});

    expect(
      await useCase(const NoParams()),
      const Right<Failure, SignInMethods?>(SignInMethods()),
    );
  });

  test('hasPassword and the record combine', () async {
    when(auth.currentStudent).thenAnswer(
      (_) async => const Student(
        firstName: 'Test',
        lastName: 'Student',
        email: 'student@example.com',
        userId: sampleUserId,
        hasPassword: false,
      ),
    );
    stubKnown({KnownProvider.google, KnownProvider.apple});

    expect(
      await useCase(const NoParams()),
      const Right<Failure, SignInMethods?>(
        SignInMethods(password: false, google: true, apple: true),
      ),
    );
  });

  test('an unreadable record still gives the password chip', () async {
    when(auth.currentStudent).thenAnswer((_) async => sampleStudent);
    when(
      () => known.read(sampleUserId),
    ).thenAnswer((_) async => const Left(Failure.cache()));

    expect(
      await useCase(const NoParams()),
      const Right<Failure, SignInMethods?>(SignInMethods()),
    );
  });

  test('null without a session', () async {
    when(auth.currentStudent).thenAnswer((_) async => null);

    expect(
      await useCase(const NoParams()),
      const Right<Failure, SignInMethods?>(null),
    );
    verifyNever(() => known.read(any()));
  });

  test('SignInMethods.has answers per provider', () {
    const methods = SignInMethods(apple: true);

    expect(methods.has(KnownProvider.apple), isTrue);
    expect(methods.has(KnownProvider.google), isFalse);
  });
}
