import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:equatable/equatable.dart';

/// What creating an account ended with, when the server answered.
///
/// Transport problems and field errors are core `Failure`s instead
/// (research R2).
sealed class CreateAccountOutcome extends Equatable {
  const CreateAccountOutcome();

  @override
  List<Object?> get props => const [];
}

/// The account exists and the follow-up sign-in worked; [session] is
/// already saved on the device (research R3).
final class AccountCreated extends CreateAccountOutcome {
  /// Creates an [AccountCreated].
  const AccountCreated(this.session);

  /// The new account's session.
  final Session session;

  @override
  List<Object?> get props => [session];
}

/// An account with this email already exists.
final class EmailAlreadyUsed extends CreateAccountOutcome {
  /// Creates an [EmailAlreadyUsed].
  const EmailAlreadyUsed();
}

/// The account was created but the follow-up sign-in failed, so the
/// student signs in by hand with [email] filled in (research R3).
final class CreatedButSignInFailed extends CreateAccountOutcome {
  /// Creates a [CreatedButSignInFailed].
  const CreatedButSignInFailed(this.email);

  /// The new account's email, normalised. Kept in memory only.
  final String email;

  @override
  List<Object?> get props => [email];

  // The email is personal data (FR-037).
  @override
  String toString() => 'CreatedButSignInFailed(…)';
}
