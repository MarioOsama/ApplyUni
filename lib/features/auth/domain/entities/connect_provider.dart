import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:equatable/equatable.dart';

/// A provider sign-in made on Connected accounts, waiting for the student's
/// password (spec 009, US9): the fresh Firebase ID token and what the
/// provider said about the student.
///
/// It lives in the cubit's memory only, never in state or storage (FR-008).
class ConnectGrant extends Equatable {
  /// Creates the grant.
  const ConnectGrant({
    required this.provider,
    required this.idToken,
    this.providerEmail,
  });

  /// The provider the student used.
  final SocialProvider provider;

  /// The Firebase ID token for the server to verify. A secret.
  final String idToken;

  /// The email the provider shared, when it did.
  final String? providerEmail;

  @override
  List<Object?> get props => [provider, idToken, providerEmail];

  // The token is a secret and the email is personal data (FR-037).
  @override
  String toString() => 'ConnectGrant(provider: ${provider.id})';
}

/// What opening the provider's sheet on Connected accounts ended with.
sealed class ConnectStartResult extends Equatable {
  const ConnectStartResult();

  @override
  List<Object?> get props => const [];
}

/// The student signed in with the provider: the password step comes next.
final class ConnectStartReady extends ConnectStartResult {
  /// Creates the result.
  const ConnectStartReady(this.grant);

  /// The sign-in to link once the password is typed.
  final ConnectGrant grant;

  @override
  List<Object?> get props => [grant];
}

/// The student closed the provider's sheet. Nothing is shown (FR-004).
final class ConnectStartCancelled extends ConnectStartResult {
  /// Creates the result.
  const ConnectStartCancelled();
}

/// The provider's sheet gave no token; the phone is signed out of it.
final class ConnectStartFailed extends ConnectStartResult {
  /// Creates the result.
  const ConnectStartFailed(this.reason);

  /// Why.
  final SocialSignInFailure reason;

  @override
  List<Object?> get props => [reason];
}
