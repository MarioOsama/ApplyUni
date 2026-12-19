import 'dart:async';

import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';

/// Signing out (T058, FR-024), alone and together with an expiry.
void main() {
  const signedIn = AuthState.authenticated(student: sampleStudent);
  const signedOut = AuthState.unauthenticated(reason: UnauthReason.signedOut);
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

  blocTest<AuthBloc, AuthState>(
    'signed in → the device is cleared, then signed out',
    build: () => build(signedIn),
    act: (bloc) => bloc.add(const AuthEvent.signOutRequested()),
    expect: () => [signedOut],
    verify: (_) {
      verify(repository.signOut).called(1);
      verifyNever(repository.expireSession);
    },
  );

  blocTest<AuthBloc, AuthState>(
    'the state changes only after the clear',
    setUp: () {
      when(repository.signOut).thenAnswer((_) => pumpEventQueue());
    },
    build: () => build(signedIn),
    act: (bloc) async {
      bloc.add(const AuthEvent.signOutRequested());
      await pumpEventQueue(times: 2);
      expect(bloc.state, signedIn);
    },
    expect: () => [signedOut],
  );

  blocTest<AuthBloc, AuthState>(
    'two taps → one sign-out',
    build: () => build(signedIn),
    act: (bloc) => bloc
      ..add(const AuthEvent.signOutRequested())
      ..add(const AuthEvent.signOutRequested()),
    expect: () => [signedOut],
    verify: (_) => verify(repository.signOut).called(1),
  );

  for (final state in [
    const AuthState.guest(),
    const AuthState.unauthenticated(),
    expired,
    signedOut,
  ]) {
    blocTest<AuthBloc, AuthState>(
      'while $state → ignored',
      build: () => build(state),
      act: (bloc) => bloc.add(const AuthEvent.signOutRequested()),
      expect: () => <AuthState>[],
      verify: (_) => verifyNever(repository.signOut),
    );
  }

  group('with an expiry at the same time (two sign-outs at once)', () {
    blocTest<AuthBloc, AuthState>(
      'sign-out first → one transition, signed out, no expiry clear',
      setUp: () {
        when(repository.signOut).thenAnswer((_) => pumpEventQueue());
      },
      build: () => build(signedIn),
      act: (bloc) async {
        bloc.add(const AuthEvent.signOutRequested());
        await pumpEventQueue(times: 1);
        expiry.add(null);
      },
      expect: () => [signedOut],
      verify: (_) {
        verify(repository.signOut).called(1);
        verifyNever(repository.expireSession);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'expiry first → one transition, expired, no sign-out',
      setUp: () {
        when(repository.expireSession).thenAnswer((_) => pumpEventQueue());
      },
      build: () => build(signedIn),
      act: (bloc) async {
        expiry.add(null);
        await pumpEventQueue(times: 1);
        bloc.add(const AuthEvent.signOutRequested());
      },
      expect: () => [expired],
      verify: (_) {
        verify(repository.expireSession).called(1);
        verifyNever(repository.signOut);
      },
    );
  });

  blocTest<AuthBloc, AuthState>(
    'signing in again after a sign-out works',
    build: () => build(signedIn),
    act: (bloc) async {
      bloc.add(const AuthEvent.signOutRequested());
      await pumpEventQueue();
      bloc.add(AuthEvent.signedIn(sampleSession));
    },
    expect: () => [signedOut, signedIn],
  );
}
