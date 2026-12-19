import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:equatable/equatable.dart';

/// What a sign-in attempt ended with, when the server answered.
///
/// Transport problems (offline, timeout, other server errors) are core
/// `Failure`s instead (research R2).
sealed class SignInOutcome extends Equatable {
  const SignInOutcome();

  @override
  List<Object?> get props => const [];
}

/// The student is signed in; [session] is already saved on the device.
final class SignedIn extends SignInOutcome {
  /// Creates a [SignedIn].
  const SignedIn(this.session);

  /// The new session.
  final Session session;

  @override
  List<Object?> get props => [session];
}

/// The email or the password is wrong. The server's reply is the same for
/// both, so the app can't tell which (SC-009).
final class InvalidCredentials extends SignInOutcome {
  /// Creates an [InvalidCredentials].
  const InvalidCredentials();
}

/// The server refused because of too many attempts (a 429, FR-045).
final class TooManyAttempts extends SignInOutcome {
  /// Creates a [TooManyAttempts].
  const TooManyAttempts();
}
