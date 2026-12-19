import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';

/// A deleted account (spec 009 US4, research R10): the repository already
/// cleared the device, so the bloc only changes state, and sends no logout.
void main() {
  const signedIn = AuthState.authenticated(student: sampleStudent);
  const deleted = AuthState.unauthenticated(
    reason: UnauthReason.accountDeleted,
  );

  late MockAuthRepository repository;

  setUp(() => repository = quietAuthRepository());

  AuthBloc build(AuthState initial) =>
      testAuthBloc(initial, repository: repository);

  blocTest<AuthBloc, AuthState>(
    "signed in → Welcome's account-deleted state, with no sign-out or logout",
    build: () => build(signedIn),
    act: (bloc) => bloc.add(const AuthEvent.accountDeleted()),
    expect: () => [deleted],
    verify: (_) {
      verifyNever(repository.signOut);
      verifyNever(repository.expireSession);
    },
  );

  blocTest<AuthBloc, AuthState>(
    'a repeated event is ignored',
    build: () => build(signedIn),
    act: (bloc) => bloc
      ..add(const AuthEvent.accountDeleted())
      ..add(const AuthEvent.accountDeleted()),
    expect: () => [deleted],
  );

  for (final state in [
    const AuthState.guest(),
    const AuthState.unauthenticated(),
    const AuthState.unauthenticated(reason: UnauthReason.expired),
  ]) {
    blocTest<AuthBloc, AuthState>(
      'while $state → ignored',
      build: () => build(state),
      act: (bloc) => bloc.add(const AuthEvent.accountDeleted()),
      expect: () => <AuthState>[],
    );
  }

  test('toString shows the event name only', () {
    expect(
      const AuthEvent.accountDeleted().toString(),
      'AuthEvent.accountDeleted()',
    );
  });
}
