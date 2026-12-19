import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:equatable/equatable.dart';

/// What `DeleteAccountUseCase` ended with: the server's answer, or what
/// happened at the provider's sheet before anything was sent (spec 009,
/// US4).
sealed class DeleteAccountResult extends Equatable {
  const DeleteAccountResult();

  @override
  List<Object?> get props => const [];
}

/// The account is deleted and the device is cleaned up.
final class DeleteAccountDone extends DeleteAccountResult {
  /// Creates the result.
  const DeleteAccountDone();
}

/// The password was refused; nothing changed.
final class DeleteAccountWrongPassword extends DeleteAccountResult {
  /// Creates the result.
  const DeleteAccountWrongPassword();
}

/// The provider sign-in was not the account's; nothing changed.
final class DeleteAccountWrongAccount extends DeleteAccountResult {
  /// Creates the result.
  const DeleteAccountWrongAccount();
}

/// The student closed the provider's sheet. Nothing was sent and nothing
/// should be shown.
final class DeleteAccountCancelled extends DeleteAccountResult {
  /// Creates the result.
  const DeleteAccountCancelled();
}

/// The provider's sheet did not give a token; nothing was sent.
final class DeleteAccountProviderFailed extends DeleteAccountResult {
  /// Creates the result.
  const DeleteAccountProviderFailed(this.reason);

  /// Why.
  final SocialSignInFailure reason;

  @override
  List<Object?> get props => [reason];
}
