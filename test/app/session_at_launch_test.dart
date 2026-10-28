import 'package:apply_uni_app/app/session_at_launch.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/auth/auth_samples.dart';

void main() {
  test('maps each launch to the bloc state and onboarding (data-model '
      '§7)', () {
    final cases = <LaunchState, (AuthState, bool)>{
      SignedInAtLaunch(sampleSession): (
        const AuthState.authenticated(student: sampleStudent),
        true,
      ),
      const ExpiredAtLaunch(): (
        const AuthState.unauthenticated(reason: UnauthReason.expired),
        true,
      ),
      const GuestAtLaunch(): (const AuthState.guest(), true),
      const SignedOutAtLaunch(onboardingSeen: true): (
        const AuthState.unauthenticated(),
        true,
      ),
      const SignedOutAtLaunch(onboardingSeen: false): (
        const AuthState.unauthenticated(),
        false,
      ),
    };
    for (final MapEntry(key: launch, value: (state, seen)) in cases.entries) {
      final session = SessionAtLaunch.from(launch);
      expect(session.authState, state, reason: '$launch');
      expect(session.onboardingSeen, seen, reason: '$launch');
    }
  });

  test('a restored session is not a new account and may return', () {
    final state = SessionAtLaunch.from(
      SignedInAtLaunch(sampleSession),
    ).authState;
    expect(
      state,
      isA<Authenticated>()
          .having((s) => s.isNewAccount, 'isNewAccount', isFalse)
          .having((s) => s.returnAllowed, 'returnAllowed', isTrue),
    );
  });
}
