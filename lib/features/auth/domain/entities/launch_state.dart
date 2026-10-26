import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:equatable/equatable.dart';

/// The session found on the device at launch (FR-017, data-model §6).
sealed class LaunchState extends Equatable {
  const LaunchState();

  @override
  List<Object?> get props => const [];
}

/// A stored session that is still valid.
final class SignedInAtLaunch extends LaunchState {
  /// Creates a [SignedInAtLaunch].
  const SignedInAtLaunch(this.session);

  /// The restored session.
  final Session session;

  @override
  List<Object?> get props => [session];
}

/// A stored session that has expired. It is already cleared.
final class ExpiredAtLaunch extends LaunchState {
  /// Creates an [ExpiredAtLaunch].
  const ExpiredAtLaunch();
}

/// No session, and the app was last left in guest mode.
final class GuestAtLaunch extends LaunchState {
  /// Creates a [GuestAtLaunch].
  const GuestAtLaunch();
}

/// No session.
final class SignedOutAtLaunch extends LaunchState {
  /// Creates a [SignedOutAtLaunch].
  const SignedOutAtLaunch({required this.onboardingSeen});

  /// Whether Welcome has been seen, so the guard can skip it.
  final bool onboardingSeen;

  @override
  List<Object?> get props => [onboardingSeen];
}
