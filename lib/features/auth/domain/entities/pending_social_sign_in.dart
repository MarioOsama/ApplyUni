import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:equatable/equatable.dart';

/// What the server said about a Google or Apple sign-in it could not finish
/// on its own (spec 009), and so which screen the student continues on.
sealed class PendingSocialOutcome extends Equatable {
  const PendingSocialOutcome();
}

/// No account has this provider: the student completes one ("Complete your
/// account").
class PendingNeedsAccount extends PendingSocialOutcome {
  /// Creates the outcome.
  const PendingNeedsAccount();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => 'PendingNeedsAccount()';
}

/// An account with the same email exists: the student links to it with its
/// password.
class PendingNeedsLink extends PendingSocialOutcome {
  /// Creates the outcome. [email] is the one the server gave for the
  /// account.
  const PendingNeedsLink(this.email);

  /// The email of the existing account.
  final String email;

  @override
  List<Object?> get props => [email];

  // An email is personal data (CLAUDE.md §7).
  @override
  String toString() => 'PendingNeedsLink(hidden)';
}

/// A social sign-in that is waiting for the student to finish it: the
/// provider's fresh ID token and what the provider said about the student.
class PendingSocialSignIn extends Equatable {
  /// Creates the pending sign-in.
  const PendingSocialSignIn({
    required this.provider,
    required this.idToken,
    required this.outcome,
    this.hints = const ProviderHints(),
    this.returnTo,
    this.appleAuthorizationCode,
  });

  /// The provider the student used.
  final SocialProvider provider;

  /// The Firebase ID token for the server to verify. A secret; never stored
  /// beyond this holder.
  final String idToken;

  /// Why the sign-in did not finish.
  final PendingSocialOutcome outcome;

  /// What the provider said about the student, to pre-fill the form.
  final ProviderHints hints;

  /// Where the student goes once signed in: a guest's `from` location.
  final String? returnTo;

  /// Apple's authorization code, to withdraw the authorization after an
  /// account deletion. Null for Google.
  final String? appleAuthorizationCode;

  @override
  List<Object?> get props => [
    provider,
    idToken,
    outcome,
    hints,
    returnTo,
    appleAuthorizationCode,
  ];

  // The token and the code are secrets, and the hints, the email and the
  // return location are personal data or can carry it.
  @override
  String toString() => 'PendingSocialSignIn(provider: ${provider.id})';
}
