import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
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

/// Holds at most one [PendingSocialSignIn] for the life of the app, in memory
/// only (spec 009, contracts/ui-routes.md "In-flow guard").
///
/// The "Complete your account", "Link account" and "Link existing" routes read
/// it, and redirect to Sign in when it is empty. It is cleared on success,
/// cancel, back out, sign-out and expiry; a restart empties it by nature.
///
/// As a [UserDataScope] it is cleared by `UserDataCleaner`.
class SocialSignInSession implements UserDataScope {
  PendingSocialSignIn? _pending;

  /// Keeps [pending], replacing any earlier one.
  // ignore: use_setters_to_change_properties, a verb reads better than a setter at call sites.
  void set(PendingSocialSignIn pending) => _pending = pending;

  /// The pending sign-in, left in place, or `null`.
  PendingSocialSignIn? peek() => _pending;

  /// The pending sign-in, which is cleared by the call, or `null`.
  PendingSocialSignIn? take() {
    final pending = _pending;
    _pending = null;
    return pending;
  }

  /// Drops the pending sign-in.
  void clear() => _pending = null;

  @override
  Future<void> onSignedOut() async => clear();

  @override
  Future<void> onSessionExpired() async => clear();

  @override
  String toString() =>
      'SocialSignInSession(${_pending == null ? 'empty' : 'pending'})';
}
