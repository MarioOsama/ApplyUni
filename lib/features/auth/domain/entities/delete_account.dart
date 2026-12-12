import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:equatable/equatable.dart';

/// What the student proves to delete the account (spec 009, US4, research
/// R10): the password, or a provider sign-in made just before the request.
///
/// Every proof is a secret, so each `toString` hides its values.
sealed class DeleteAccountProof extends Equatable {
  const DeleteAccountProof();
}

/// The account's [password], as typed (AD.3).
final class DeleteWithPassword extends DeleteAccountProof {
  /// Creates the proof.
  const DeleteWithPassword(this.password);

  /// The password, never trimmed.
  final String password;

  @override
  List<Object?> get props => [password];

  @override
  String toString() => 'DeleteWithPassword(hidden)';
}

/// A fresh sign-in with [provider] (AD.5): the request carries [idToken].
final class DeleteWithProvider extends DeleteAccountProof {
  /// Creates the proof.
  const DeleteWithProvider({
    required this.provider,
    required this.idToken,
    this.appleCode,
  });

  /// The provider the student signed in with.
  final SocialProvider provider;

  /// The fresh Firebase ID token (under 5 minutes old).
  final String idToken;

  /// Apple's authorization code, to withdraw the authorization after the
  /// deletion; null for Google, or when Apple sent none.
  final String? appleCode;

  @override
  List<Object?> get props => [provider, idToken, appleCode];

  @override
  String toString() => 'DeleteWithProvider(provider: ${provider.id})';
}

/// A password account this phone knows is linked to Apple (AD.5b): the
/// request carries the [password] only. The [appleCode] from the Apple
/// sign-in made right before it is kept to withdraw Apple's authorization.
final class DeleteWithPasswordAndApple extends DeleteAccountProof {
  /// Creates the proof.
  const DeleteWithPasswordAndApple({required this.password, this.appleCode});

  /// The password, never trimmed.
  final String password;

  /// Apple's authorization code; null when Apple sent none.
  final String? appleCode;

  @override
  List<Object?> get props => [password, appleCode];

  @override
  String toString() => 'DeleteWithPasswordAndApple(hidden)';
}

/// What the server answered to a deletion request (contracts/account-api.md).
///
/// Transport problems (offline, timeout, 5xx, 401) are core `Failure`s.
enum DeleteAccountOutcome {
  /// The account is deleted and the device is already cleaned up.
  deleted,

  /// The password was refused ("Incorrect password."): AD.4.
  wrongPassword,

  /// The provider token was refused: it isn't the account's sign-in (US4
  /// scenario 5a).
  ///
  /// Captured on 2026-12-12: a token of another Google account answers 400
  /// "Please sign in again to confirm the deletion.", and the repository reads
  /// any 400 to a token proof as this (spec 009 R10).
  wrongAccount,
}
