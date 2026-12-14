import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:equatable/equatable.dart';

/// Why a provider sign-in did not go through, as far as a screen needs to
/// tell apart (spec 009, FR-008, FR-009).
enum SocialSignInFailure {
  /// The phone or the server could not be reached.
  network,

  /// The server took too long.
  timeout,

  /// The server refused the provider's token.
  refused,

  /// The account isn't a student's, so email and password are the way in.
  studentsOnly,

  /// Firebase already has an account with this email under another provider.
  otherAccountExists,

  /// The provider can't be used on this phone.
  unavailable,

  /// The server failed or answered something unexpected.
  server,

  /// Anything else.
  unknown,
}

/// What `SocialSignInUseCase` ended with: independent of any screen.
sealed class ProviderSignInResult extends Equatable {
  const ProviderSignInResult();

  @override
  List<Object?> get props => const [];
}

/// The student is signed in; [session] is already saved on the device.
final class ProviderSignedIn extends ProviderSignInResult {
  /// Creates the result.
  const ProviderSignedIn(this.session);

  /// The new session.
  final Session session;

  @override
  List<Object?> get props => [session];
}

/// The student closed the provider's sheet. Nothing was sent and nothing
/// should be shown (FR-004).
final class ProviderCancelled extends ProviderSignInResult {
  /// Creates the result.
  const ProviderCancelled();
}

/// No account has this provider yet: the pending sign-in waits for "Complete
/// your account".
final class ProviderNeedsAccount extends ProviderSignInResult {
  /// Creates the result.
  const ProviderNeedsAccount();
}

/// A password account has the provider's email: the pending sign-in waits
/// for "Link account".
final class ProviderNeedsLink extends ProviderSignInResult {
  /// Creates the result.
  const ProviderNeedsLink();
}

/// The sign-in did not finish; the student is signed out of the provider.
final class ProviderFailed extends ProviderSignInResult {
  /// Creates the result.
  const ProviderFailed(this.reason);

  /// Why.
  final SocialSignInFailure reason;

  @override
  List<Object?> get props => [reason];
}
