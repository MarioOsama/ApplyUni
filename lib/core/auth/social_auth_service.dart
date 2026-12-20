import 'package:equatable/equatable.dart';

/// A sign-in provider the app can offer (spec 009).
enum SocialProvider {
  /// Google, on Android and iPhone.
  google('google.com'),

  /// Apple, on iPhone only.
  apple('apple.com');

  const SocialProvider(this.id);

  /// The provider's id in Firebase and on the server.
  final String id;
}

/// What the provider told the app about the student, kept in memory to
/// pre-fill the "Complete your account" form (spec 009). Never stored.
class ProviderHints extends Equatable {
  /// Creates the hints. Any of them may be missing: Apple sends a name on the
  /// first sign-in only, and may hide the email behind a relay address.
  const ProviderHints({this.firstName, this.lastName, this.email});

  /// The first name, when the provider gave one.
  final String? firstName;

  /// The last name, when the provider gave one.
  final String? lastName;

  /// The email, when the provider gave one.
  final String? email;

  @override
  List<Object?> get props => [firstName, lastName, email];

  // Personal data must not reach a log line or a crash report through string
  // interpolation (CLAUDE.md §7).
  @override
  String toString() => 'ProviderHints(hidden)';
}

/// The outcome of [SocialAuthService.signIn].
sealed class SocialSignInResult extends Equatable {
  const SocialSignInResult();
}

/// The student signed in with the provider.
class SocialSignedIn extends SocialSignInResult {
  /// Creates the result.
  const SocialSignedIn({
    required this.provider,
    required this.idToken,
    this.hints = const ProviderHints(),
    this.appleAuthorizationCode,
  });

  /// The provider the student used.
  final SocialProvider provider;

  /// A fresh Firebase ID token, for the server to verify. Valid for an hour.
  final String idToken;

  /// What the provider said about the student.
  final ProviderHints hints;

  /// Apple's authorization code, to withdraw the authorization after an
  /// account deletion (`SocialAuthService.revokeApple`). Null for Google, and
  /// when Apple sent none.
  final String? appleAuthorizationCode;

  @override
  List<Object?> get props => [
    provider,
    idToken,
    hints,
    appleAuthorizationCode,
  ];

  // The token and the code are secrets, and the hints are personal data.
  @override
  String toString() => 'SocialSignedIn(provider: ${provider.id})';
}

/// The student closed the provider's sheet. A normal outcome, not an error.
class SocialCancelled extends SocialSignInResult {
  /// Creates the result.
  const SocialCancelled();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => 'SocialCancelled()';
}

/// The sign-in did not finish.
class SocialFailed extends SocialSignInResult {
  /// Creates the result.
  const SocialFailed(this.reason);

  /// Why it failed.
  final SocialFailureReason reason;

  @override
  List<Object?> get props => [reason];

  @override
  String toString() => 'SocialFailed(${reason.name})';
}

/// Why a sign-in failed, as far as the screen needs to tell apart.
enum SocialFailureReason {
  /// The phone could not reach the provider or Firebase.
  network,

  /// Firebase already has an account with this email under another provider.
  otherAccountExists,

  /// The provider can't be used here: no Play services, or the provider is
  /// not set up.
  unavailable,

  /// Anything else.
  unknown,
}

/// Signs the student in with Google or Apple through Firebase.
///
/// Features and use cases see only this contract, never the Firebase or
/// Google packages. Implementations report errors by code only: a provider's
/// message can carry the student's email (research R19).
abstract interface class SocialAuthService {
  /// The providers this phone can offer: Google everywhere, Apple on iOS only.
  List<SocialProvider> get available;

  /// Opens the provider's sheet and returns a fresh Firebase ID token.
  ///
  /// Never throws: cancel is [SocialCancelled], everything else that goes
  /// wrong is [SocialFailed].
  Future<SocialSignInResult> signIn(SocialProvider provider);

  /// Withdraws Apple's authorization with the code from the last Apple
  /// sign-in. Never throws; returns whether it worked.
  Future<bool> revokeApple(String authorizationCode);

  /// Deletes the Firebase user this phone is signed in as, after an account
  /// deletion (audit A-150), so no provider id, email or name stays in the
  /// Firebase project. Returns true only when a user was deleted; false when
  /// there was none or Firebase refused (for example `requires-recent-login`).
  /// Never throws.
  Future<bool> deleteSignedInUser();

  /// Signs out of Firebase and Google, so the next sign-in shows the account
  /// chooser again. Never throws.
  Future<void> signOut();
}
