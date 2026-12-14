import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:equatable/equatable.dart';

/// What the server answered to a provider sign-in (`Auth/social-login`),
/// when it answered (spec 009, research R2).
///
/// Transport problems (offline, timeout, 5xx) are core `Failure`s instead.
sealed class SocialLoginOutcome extends Equatable {
  const SocialLoginOutcome();

  @override
  List<Object?> get props => const [];
}

/// The provider account is known: the student is signed in and [session] is
/// already saved on the device.
final class SocialLoginSignedIn extends SocialLoginOutcome {
  /// Creates the outcome.
  const SocialLoginSignedIn(this.session);

  /// The new session.
  final Session session;

  @override
  List<Object?> get props => [session];
}

/// No student has this provider account: the student completes one. [hints]
/// are what the server knows from the token, to pre-fill the form.
final class SocialLoginNeedsAccount extends SocialLoginOutcome {
  /// Creates the outcome.
  const SocialLoginNeedsAccount(this.hints);

  /// The names and email the server read from the token; any may be null.
  final ProviderHints hints;

  @override
  List<Object?> get props => [hints];
}

/// A password account has the provider's email: the student links it with
/// the account's password.
final class SocialLoginNeedsLink extends SocialLoginOutcome {
  /// Creates the outcome.
  const SocialLoginNeedsLink(this.email);

  /// The email of the existing account. Kept in memory only.
  final String email;

  @override
  List<Object?> get props => [email];

  // An email is personal data (FR-037).
  @override
  String toString() => 'SocialLoginNeedsLink(hidden)';
}

/// The server refused the provider sign-in, or answered something the app
/// can't act on (an unknown status). The student stays signed out.
final class SocialLoginRefused extends SocialLoginOutcome {
  /// Creates the outcome.
  const SocialLoginRefused();

  @override
  String toString() => 'SocialLoginRefused()';
}

/// The server refused because the account isn't a student's: the student is
/// asked to use email and password.
final class SocialLoginStudentsOnly extends SocialLoginOutcome {
  /// Creates the outcome.
  const SocialLoginStudentsOnly();

  @override
  String toString() => 'SocialLoginStudentsOnly()';
}

/// What completing an account from a provider sign-in (`Auth/create` with an
/// `idToken`) ended with, when the server answered (spec 009, research R2).
sealed class CompleteAccountOutcome extends Equatable {
  const CompleteAccountOutcome();

  @override
  List<Object?> get props => const [];
}

/// The account exists and the student is signed in; [session] is saved.
final class AccountCompleted extends CompleteAccountOutcome {
  /// Creates the outcome.
  const AccountCompleted(this.session);

  /// The new account's session.
  final Session session;

  @override
  List<Object?> get props => [session];
}

/// Another account uses the phone number.
final class CompletePhoneTaken extends CompleteAccountOutcome {
  /// Creates the outcome.
  const CompletePhoneTaken();
}

/// Another account uses the email: the student links to it instead.
///
/// The server's reply names no account, so the use case keeps the email that
/// was sent for the link screen.
final class CompleteEmailTaken extends CompleteAccountOutcome {
  /// Creates the outcome.
  const CompleteEmailTaken();
}

/// The provider account is already registered, and signing in again with the
/// same token gave no session and no screen to go on to (the repository
/// tries that first, so a lost create reply still signs the student in).
final class CompleteAlreadyRegistered extends CompleteAccountOutcome {
  /// Creates the outcome.
  const CompleteAlreadyRegistered();
}

/// The server refused the token, usually because it expired while the
/// student filled in the form.
final class CompleteRefused extends CompleteAccountOutcome {
  /// Creates the outcome.
  const CompleteRefused();
}

/// What linking a provider to a password account (`Auth/social-link`) ended
/// with, when the server answered (spec 009, research R2).
sealed class LinkOutcome extends Equatable {
  const LinkOutcome();

  @override
  List<Object?> get props => const [];
}

/// The provider is linked and the student is signed in; [session] is saved.
///
/// The server answers a repeated link with this too (research R2, G7).
final class LinkSignedIn extends LinkOutcome {
  /// Creates the outcome.
  const LinkSignedIn(this.session);

  /// The session of the linked account.
  final Session session;

  @override
  List<Object?> get props => [session];
}

/// The password is wrong, or no account has the email that was typed.
final class LinkWrongPassword extends LinkOutcome {
  /// Creates the outcome.
  const LinkWrongPassword();
}

/// The provider account is linked to another user.
final class LinkLinkedElsewhere extends LinkOutcome {
  /// Creates the outcome.
  const LinkLinkedElsewhere();
}

/// The provider is already linked to this account. Only a Connect reply can
/// say so: a repeated link answers as a sign-in.
final class LinkAlreadyLinked extends LinkOutcome {
  /// Creates the outcome.
  const LinkAlreadyLinked();
}

/// The server refused the token, usually because it expired.
final class LinkRefused extends LinkOutcome {
  /// Creates the outcome.
  const LinkRefused();
}
