import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';

/// What bootstrap starts the session with: `AuthBloc`'s initial state and
/// whether Welcome was seen (data-model §7 and §9).
class SessionAtLaunch {
  /// Creates the start values.
  const SessionAtLaunch({
    required this.authState,
    required this.onboardingSeen,
  });

  /// Maps the stored session found at launch (FR-017).
  ///
  /// A session, saved or expired, or guest mode, means the student got past
  /// Welcome before.
  factory SessionAtLaunch.from(LaunchState launch) => switch (launch) {
    SignedInAtLaunch(:final session) => SessionAtLaunch(
      authState: AuthState.authenticated(student: session.student),
      onboardingSeen: true,
    ),
    ExpiredAtLaunch() => const SessionAtLaunch(
      authState: AuthState.unauthenticated(reason: UnauthReason.expired),
      onboardingSeen: true,
    ),
    GuestAtLaunch() => const SessionAtLaunch(
      authState: AuthState.guest(),
      onboardingSeen: true,
    ),
    SignedOutAtLaunch(:final onboardingSeen) => SessionAtLaunch(
      authState: const AuthState.unauthenticated(),
      onboardingSeen: onboardingSeen,
    ),
  };

  /// `AuthBloc`'s initial state.
  final AuthState authState;

  /// The seed of the guard's `OnboardingStatus`.
  final bool onboardingSeen;
}
