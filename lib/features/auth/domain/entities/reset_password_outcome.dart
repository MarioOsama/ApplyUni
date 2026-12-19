import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:equatable/equatable.dart';

/// What a password reset ended with, when the server answered
/// (spec 004 research R2, R3).
///
/// A password the server refuses is a validation `Failure` on
/// `NewPassword`, and transport problems are core `Failure`s.
sealed class ResetPasswordOutcome extends Equatable {
  const ResetPasswordOutcome();

  @override
  List<Object?> get props => const [];
}

/// The password was reset and the sign-in with it worked; [session] is
/// already saved on the device (FR-018).
final class PasswordResetAndSignedIn extends ResetPasswordOutcome {
  /// Creates a [PasswordResetAndSignedIn].
  const PasswordResetAndSignedIn(this.session);

  /// The new session.
  final Session session;

  @override
  List<Object?> get props => [session];
}

/// The password was reset but the sign-in after it failed, so the student
/// signs in by hand with [email] filled in (FR-019). Never a failure: the
/// password did change.
final class PasswordResetButSignInFailed extends ResetPasswordOutcome {
  /// Creates a [PasswordResetButSignInFailed].
  const PasswordResetButSignInFailed(this.email);

  /// The account's email, normalised. Kept in memory only.
  final String email;

  @override
  List<Object?> get props => [email];

  // The email is personal data (FR-032).
  @override
  String toString() => 'PasswordResetButSignInFailed(…)';
}

/// The server refused the code at reset time; [reason] says why (FR-014).
final class ResetCodeRejected extends ResetPasswordOutcome {
  /// Creates a [ResetCodeRejected].
  ///
  /// [reason] is a rejection: [CodeInvalid], [CodeExpired] or
  /// [CodeAttemptsExceeded], never [CodeAccepted].
  const ResetCodeRejected(this.reason)
    : assert(reason is! CodeAccepted, 'An accepted code is not a rejection');

  /// Why the code was refused.
  final VerifyCodeOutcome reason;

  @override
  List<Object?> get props => [reason];
}
