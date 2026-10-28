import 'dart:async';

import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';

/// The session ending during use, and the return after it (T053, FR-028).
void main() {
  const signedIn = AuthState.authenticated(student: sampleStudent);
  const expired = AuthState.unauthenticated(reason: UnauthReason.expired);

  late MockAuthRepository repository;
  late StreamController<void> expiry;

  setUp(() {
    repository = quietAuthRepository();
    expiry = StreamController<void>.broadcast();
    when(() => repository.sessionExpired).thenAnswer((_) => expiry.stream);
  });

  tearDown(() => expiry.close());

  AuthBloc build(AuthState initial) =>
      testAuthBloc(initial, repository: repository);

  group('the server rejects the session', () {
    blocTest<AuthBloc, AuthState>(
      'signed in → the session is cleared, then expired',
      build: () => build(signedIn),
      act: (_) => expiry.add(null),
      expect: () => [expired],
      verify: (_) => verify(repository.expireSession).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      '5 expiry events → one transition and one clear (SC-003)',
      build: () => build(signedIn),
      act: (_) {
        for (var i = 0; i < 5; i++) {
          expiry.add(null);
        }
      },
      expect: () => [expired],
      verify: (_) => verify(repository.expireSession).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'the state changes only after the clear',
      setUp: () {
        when(repository.expireSession).thenAnswer((_) async {
          // Still signed in while the session is cleared.
          await pumpEventQueue();
        });
      },
      build: () => build(signedIn),
      act: (bloc) async {
        expiry.add(null);
        await pumpEventQueue(times: 2);
        expect(bloc.state, signedIn);
      },
      expect: () => [expired],
    );

    for (final state in [
      const AuthState.guest(),
      const AuthState.unauthenticated(),
      expired,
    ]) {
      blocTest<AuthBloc, AuthState>(
        'while $state → ignored',
        build: () => build(state),
        act: (_) => expiry.add(null),
        expect: () => <AuthState>[],
        verify: (_) => verifyNever(repository.expireSession),
      );
    }

    test('close stops listening', () async {
      final bloc = build(signedIn);
      await bloc.close();
      expect(expiry.hasListener, isFalse);
      expiry.add(null);
      await pumpEventQueue();
      verifyNever(repository.expireSession);
    });
  });

  group('the return after an expiry (FR-028)', () {
    final other = Session(
      token: 'other.token.sig',
      userId: '00000000-0000-0000-0000-000000000002',
      expiresAt: sampleExpiresAt,
      student: sampleStudent,
    );

    void returning({required bool value}) => when(
      () => repository.isReturningStudent(any()),
    ).thenAnswer((_) async => value);

    blocTest<AuthBloc, AuthState>(
      'the same student signs in → return allowed',
      setUp: () => returning(value: true),
      build: () => build(expired),
      act: (bloc) => bloc.add(AuthEvent.signedIn(sampleSession)),
      expect: () => [signedIn],
      verify: (_) =>
          verify(() => repository.isReturningStudent(sampleSession)).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'another student signs in → no return',
      setUp: () => returning(value: false),
      build: () => build(expired),
      act: (bloc) => bloc.add(AuthEvent.signedIn(other)),
      expect: () => const [
        AuthState.authenticated(student: sampleStudent, returnAllowed: false),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'two sign-ins at once check the marker once',
      setUp: () => returning(value: false),
      build: () => build(expired),
      act: (bloc) => bloc
        ..add(AuthEvent.signedIn(other))
        ..add(AuthEvent.signedIn(other)),
      expect: () => const [
        AuthState.authenticated(student: sampleStudent, returnAllowed: false),
      ],
      verify: (_) =>
          verify(() => repository.isReturningStudent(any())).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'a new account after an expiry never returns to that screen',
      setUp: () => returning(value: false),
      build: () => build(expired),
      act: (bloc) => bloc.add(AuthEvent.accountCreated(other)),
      expect: () => const [
        AuthState.authenticated(
          student: sampleStudent,
          isNewAccount: true,
          returnAllowed: false,
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'Start exploring keeps the answer',
      setUp: () => returning(value: false),
      build: () => build(expired),
      act: (bloc) async {
        bloc.add(AuthEvent.accountCreated(other));
        // Start exploring comes once Account created is on screen.
        await pumpEventQueue();
        bloc.add(const AuthEvent.welcomeAcknowledged());
      },
      skip: 1,
      expect: () => const [
        AuthState.authenticated(student: sampleStudent, returnAllowed: false),
      ],
    );
  });
}
