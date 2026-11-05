import 'dart:async';

import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';

/// A reset whose sign-in failed (spec 004 T031, FR-019, FR-027): Sign in
/// opens with the email and the "password updated" note.
void main() {
  const email = 'student@example.com';
  const signedIn = AuthState.authenticated(student: sampleStudent);
  const reset = AuthState.unauthenticated(
    reason: UnauthReason.passwordReset,
    prefillEmail: email,
  );
  const event = AuthEvent.passwordResetButSignInFailed(email);

  late MockAuthRepository repository;
  late MockAuthPreferencesRepository preferences;
  late StreamController<void> expiry;

  setUp(() {
    repository = quietAuthRepository();
    preferences = quietAuthPreferences();
    expiry = StreamController<void>.broadcast();
    when(() => repository.sessionExpired).thenAnswer((_) => expiry.stream);
  });

  tearDown(() => expiry.close());

  AuthBloc build(AuthState initial) => testAuthBloc(
    initial,
    repository: repository,
    preferences: preferences,
  );

  group('signed in (the own-account reset)', () {
    blocTest<AuthBloc, AuthState>(
      'the session ends as a sign-out does, then Sign in gets the email',
      build: () => build(signedIn),
      act: (bloc) => bloc.add(event),
      expect: () => [reset],
      verify: (_) {
        verify(repository.signOut).called(1);
        // The change-password count goes with the session (FR-024a).
        verify(preferences.clearChangeAttempts).called(1);
        verifyNever(repository.expireSession);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'the state changes only after the device is cleared',
      setUp: () {
        when(repository.signOut).thenAnswer((_) => pumpEventQueue());
      },
      build: () => build(signedIn),
      act: (bloc) async {
        bloc.add(event);
        await pumpEventQueue(times: 2);
        expect(bloc.state, signedIn);
      },
      expect: () => [reset],
    );

    blocTest<AuthBloc, AuthState>(
      'twice → one sign-out, one transition',
      build: () => build(signedIn),
      act: (bloc) => bloc
        ..add(event)
        ..add(event),
      expect: () => [reset],
      verify: (_) => verify(repository.signOut).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'an expiry while it ends the session is ignored',
      setUp: () {
        when(repository.signOut).thenAnswer((_) => pumpEventQueue());
      },
      build: () => build(signedIn),
      act: (bloc) async {
        bloc.add(event);
        await pumpEventQueue(times: 1);
        expiry.add(null);
      },
      expect: () => [reset],
      verify: (_) => verifyNever(repository.expireSession),
    );

    blocTest<AuthBloc, AuthState>(
      'while a sign-out ends the session → ignored',
      setUp: () {
        when(repository.signOut).thenAnswer((_) => pumpEventQueue());
      },
      build: () => build(signedIn),
      act: (bloc) async {
        bloc.add(const AuthEvent.signOutRequested());
        await pumpEventQueue(times: 1);
        bloc.add(event);
      },
      expect: () => [
        const AuthState.unauthenticated(reason: UnauthReason.signedOut),
      ],
      verify: (_) => verify(repository.signOut).called(1),
    );
  });

  for (final initial in [
    const AuthState.guest(),
    const AuthState.unauthenticated(),
    const AuthState.unauthenticated(reason: UnauthReason.expired),
  ]) {
    blocTest<AuthBloc, AuthState>(
      '$initial (the public reset) → Sign in gets the email; no session '
      'to end',
      build: () => build(initial),
      act: (bloc) => bloc.add(event),
      expect: () => [reset],
      verify: (_) => verifyNever(repository.signOut),
    );
  }

  blocTest<AuthBloc, AuthState>(
    'Sign in took the note → the next Sign in opens without it',
    build: () => build(reset),
    act: (bloc) => bloc.add(const AuthEvent.signInNoticeShown()),
    expect: () => [const AuthState.unauthenticated()],
  );

  test('the email never shows in the event or the state', () {
    expect(event.toString(), isNot(contains(email)));
    expect(reset.toString(), isNot(contains(email)));
  });
}
