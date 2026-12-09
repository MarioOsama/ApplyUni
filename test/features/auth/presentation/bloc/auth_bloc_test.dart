import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';

void main() {
  const signedOut = AuthState.unauthenticated();
  const signedIn = AuthState.authenticated(student: sampleStudent);
  const newAccount = AuthState.authenticated(
    student: sampleStudent,
    isNewAccount: true,
  );
  const createdButFailed = AuthState.unauthenticated(
    reason: UnauthReason.accountCreated,
    prefillEmail: 'student+003@example.com',
  );

  AuthBloc build(AuthState initial) => testAuthBloc(initial);

  test('starts in the given state', () async {
    final bloc = build(const AuthState.guest());
    expect(bloc.state, const AuthState.guest());
    await bloc.close();
  });

  group('signedIn', () {
    for (final from in [
      signedOut,
      const AuthState.unauthenticated(reason: UnauthReason.expired),
      createdButFailed,
      const AuthState.guest(),
    ]) {
      blocTest<AuthBloc, AuthState>(
        'from $from → authenticated, return allowed',
        build: () => build(from),
        act: (bloc) => bloc.add(AuthEvent.signedIn(sampleSession)),
        expect: () => [signedIn],
        verify: (bloc) {
          expect(bloc.state.isSignedIn, isTrue);
          expect((bloc.state as Authenticated).returnAllowed, isTrue);
          expect((bloc.state as Authenticated).isNewAccount, isFalse);
        },
      );
    }

    blocTest<AuthBloc, AuthState>(
      'while authenticated → ignored',
      build: () => build(newAccount),
      act: (bloc) => bloc.add(AuthEvent.signedIn(sampleSession)),
      expect: () => <AuthState>[],
    );

    blocTest<AuthBloc, AuthState>(
      'twice → one transition',
      build: () => build(signedOut),
      act: (bloc) => bloc
        ..add(AuthEvent.signedIn(sampleSession))
        ..add(AuthEvent.signedIn(sampleSession)),
      expect: () => [signedIn],
    );
  });

  group('accountCreated', () {
    blocTest<AuthBloc, AuthState>(
      'from unauthenticated → authenticated(isNewAccount)',
      build: () => build(signedOut),
      act: (bloc) => bloc.add(AuthEvent.accountCreated(sampleSession)),
      expect: () => [newAccount],
    );

    blocTest<AuthBloc, AuthState>(
      'from guest → authenticated(isNewAccount)',
      build: () => build(const AuthState.guest()),
      act: (bloc) => bloc.add(AuthEvent.accountCreated(sampleSession)),
      expect: () => [newAccount],
    );

    blocTest<AuthBloc, AuthState>(
      'while authenticated → ignored',
      build: () => build(signedIn),
      act: (bloc) => bloc.add(AuthEvent.accountCreated(sampleSession)),
      expect: () => <AuthState>[],
    );
  });

  group('createdButSignInFailed', () {
    blocTest<AuthBloc, AuthState>(
      'from unauthenticated → unauthenticated(accountCreated, email)',
      build: () => build(signedOut),
      act: (bloc) => bloc.add(
        const AuthEvent.createdButSignInFailed('student+003@example.com'),
      ),
      expect: () => [createdButFailed],
    );

    blocTest<AuthBloc, AuthState>(
      'from guest → unauthenticated(accountCreated, email)',
      build: () => build(const AuthState.guest()),
      act: (bloc) => bloc.add(
        const AuthEvent.createdButSignInFailed('student+003@example.com'),
      ),
      expect: () => [createdButFailed],
    );

    blocTest<AuthBloc, AuthState>(
      'twice → one transition',
      build: () => build(signedOut),
      act: (bloc) => bloc
        ..add(const AuthEvent.createdButSignInFailed('student+003@example.com'))
        ..add(
          const AuthEvent.createdButSignInFailed('student+003@example.com'),
        ),
      expect: () => [createdButFailed],
    );

    blocTest<AuthBloc, AuthState>(
      'while authenticated → ignored',
      build: () => build(signedIn),
      act: (bloc) => bloc.add(
        const AuthEvent.createdButSignInFailed('student+003@example.com'),
      ),
      expect: () => <AuthState>[],
    );
  });

  group('welcomeAcknowledged', () {
    blocTest<AuthBloc, AuthState>(
      'from a new account → authenticated, not new, student kept',
      build: () => build(newAccount),
      act: (bloc) => bloc.add(const AuthEvent.welcomeAcknowledged()),
      expect: () => [signedIn],
    );

    blocTest<AuthBloc, AuthState>(
      'keeps returnAllowed',
      build: () => build(
        const AuthState.authenticated(
          student: sampleStudent,
          isNewAccount: true,
          returnAllowed: false,
        ),
      ),
      act: (bloc) => bloc.add(const AuthEvent.welcomeAcknowledged()),
      expect: () => [
        const AuthState.authenticated(
          student: sampleStudent,
          returnAllowed: false,
        ),
      ],
    );

    for (final from in [signedIn, signedOut, const AuthState.guest()]) {
      blocTest<AuthBloc, AuthState>(
        'from $from → ignored',
        build: () => build(from),
        act: (bloc) => bloc.add(const AuthEvent.welcomeAcknowledged()),
        expect: () => <AuthState>[],
      );
    }
  });

  group('signInNoticeShown', () {
    blocTest<AuthBloc, AuthState>(
      'from expired → signed out with no reason',
      build: () =>
          build(const AuthState.unauthenticated(reason: UnauthReason.expired)),
      act: (bloc) => bloc.add(const AuthEvent.signInNoticeShown()),
      expect: () => [const AuthState.unauthenticated()],
    );

    blocTest<AuthBloc, AuthState>(
      'from account deleted → signed out with no reason (Welcome took the '
      'toast)',
      build: () => build(
        const AuthState.unauthenticated(reason: UnauthReason.accountDeleted),
      ),
      act: (bloc) => bloc.add(const AuthEvent.signInNoticeShown()),
      expect: () => [const AuthState.unauthenticated()],
    );

    blocTest<AuthBloc, AuthState>(
      'from account created → no reason and no prefill',
      build: () => build(createdButFailed),
      act: (bloc) => bloc.add(const AuthEvent.signInNoticeShown()),
      expect: () => [const AuthState.unauthenticated()],
    );

    for (final from in [
      signedOut,
      const AuthState.unauthenticated(reason: UnauthReason.signedOut),
      const AuthState.guest(),
      signedIn,
    ]) {
      blocTest<AuthBloc, AuthState>(
        'from $from → ignored',
        build: () => build(from),
        act: (bloc) => bloc.add(const AuthEvent.signInNoticeShown()),
        expect: () => <AuthState>[],
      );
    }
  });

  group('state getters', () {
    test('isSignedIn, isGuest and student', () {
      expect(signedIn.isSignedIn, isTrue);
      expect(signedIn.isGuest, isFalse);
      expect(signedIn.student, sampleStudent);

      expect(const AuthState.guest().isGuest, isTrue);
      expect(const AuthState.guest().isSignedIn, isFalse);
      expect(const AuthState.guest().student, isNull);

      expect(signedOut.isSignedIn, isFalse);
      expect(signedOut.isGuest, isFalse);
      expect(signedOut.student, isNull);
      expect(signedOut, const AuthState.unauthenticated());
    });
  });

  group('nothing personal is printed (FR-037)', () {
    test('states', () {
      for (final state in [
        signedOut,
        createdButFailed,
        const AuthState.guest(),
        signedIn,
        newAccount,
      ]) {
        final text = state.toString();
        expect(text, isNot(contains('example.com')), reason: text);
        expect(text, isNot(contains('Test')), reason: text);
      }
      expect(createdButFailed.toString(), contains('accountCreated'));
      expect(
        const AuthState.unauthenticated(
          reason: UnauthReason.accountDeleted,
        ).toString(),
        contains('accountDeleted'),
      );
      expect(newAccount.toString(), contains('isNewAccount: true'));
    });

    test('events', () {
      for (final event in [
        AuthEvent.signedIn(sampleSession),
        AuthEvent.accountCreated(sampleSession),
        const AuthEvent.createdButSignInFailed('student+003@example.com'),
        const AuthEvent.welcomeAcknowledged(),
        const AuthEvent.signInNoticeShown(),
        const AuthEvent.guestRequested(),
        const AuthEvent.signOutRequested(),
        const AuthEvent.sessionExpired(),
      ]) {
        final text = event.toString();
        expect(text, isNot(contains('example.com')), reason: text);
        expect(text, isNot(contains(sampleSession.token)), reason: text);
        expect(text, startsWith('AuthEvent.'));
      }
    });
  });
}
