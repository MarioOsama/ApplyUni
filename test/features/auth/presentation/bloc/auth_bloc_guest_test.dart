import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';

/// "Continue as guest" (T061, FR-030, FR-039).
void main() {
  const signedIn = AuthState.authenticated(student: sampleStudent);

  late MockAuthPreferencesRepository preferences;

  setUp(() => preferences = quietAuthPreferences());

  AuthBloc build(AuthState initial) =>
      testAuthBloc(initial, preferences: preferences);

  for (final initial in [
    const AuthState.unauthenticated(),
    const AuthState.unauthenticated(reason: UnauthReason.signedOut),
    const AuthState.unauthenticated(reason: UnauthReason.expired),
  ]) {
    blocTest<AuthBloc, AuthState>(
      'from $initial → guest mode is saved, then guest',
      build: () => build(initial),
      act: (bloc) => bloc.add(const AuthEvent.guestRequested()),
      expect: () => [const AuthState.guest()],
      verify: (_) => verify(preferences.continueAsGuest).called(1),
    );
  }

  blocTest<AuthBloc, AuthState>(
    'the state changes only after the save',
    setUp: () {
      when(preferences.continueAsGuest).thenAnswer((_) => pumpEventQueue());
    },
    build: () => build(const AuthState.unauthenticated()),
    act: (bloc) async {
      bloc.add(const AuthEvent.guestRequested());
      await pumpEventQueue(times: 2);
      expect(bloc.state, const AuthState.unauthenticated());
    },
    expect: () => [const AuthState.guest()],
  );

  blocTest<AuthBloc, AuthState>(
    'two taps → one save, one state',
    build: () => build(const AuthState.unauthenticated()),
    act: (bloc) => bloc
      ..add(const AuthEvent.guestRequested())
      ..add(const AuthEvent.guestRequested()),
    expect: () => [const AuthState.guest()],
    verify: (_) => verify(preferences.continueAsGuest).called(1),
  );

  for (final initial in [const AuthState.guest(), signedIn]) {
    blocTest<AuthBloc, AuthState>(
      'from $initial → ignored',
      build: () => build(initial),
      act: (bloc) => bloc.add(const AuthEvent.guestRequested()),
      expect: () => <AuthState>[],
      verify: (_) => verifyNever(preferences.continueAsGuest),
    );
  }

  blocTest<AuthBloc, AuthState>(
    'a sign-in that ends while guest mode is saved wins',
    setUp: () {
      when(preferences.continueAsGuest).thenAnswer((_) => pumpEventQueue());
    },
    build: () => build(const AuthState.unauthenticated()),
    act: (bloc) => bloc
      ..add(const AuthEvent.guestRequested())
      ..add(AuthEvent.signedIn(sampleSession)),
    expect: () => [signedIn],
  );

  blocTest<AuthBloc, AuthState>(
    'a guest who signs in is signed in',
    build: () => build(const AuthState.guest()),
    act: (bloc) => bloc.add(AuthEvent.signedIn(sampleSession)),
    expect: () => [signedIn],
  );
}
