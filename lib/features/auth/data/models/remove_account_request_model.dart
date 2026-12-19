import 'package:json_annotation/json_annotation.dart';

part 'remove_account_request_model.g.dart';

/// The body of `POST /api/Auth/remove-account` (spec 009,
/// contracts/account-api.md): the proof of identity for a deletion, a
/// password **or** a fresh provider ID token, never both.
@JsonSerializable(createFactory: false, includeIfNull: false)
class RemoveAccountRequestModel {
  /// Proves identity with the account's [password], as typed.
  const RemoveAccountRequestModel.password(String this.password)
    : idToken = null;

  /// Proves identity with a fresh provider [idToken] (under 5 minutes old).
  const RemoveAccountRequestModel.idToken(String this.idToken)
    : password = null;

  /// The password, or null when the proof is a token.
  final String? password;

  /// The provider ID token, or null when the proof is a password.
  final String? idToken;

  /// The JSON body, with exactly one key.
  Map<String, dynamic> toJson() => _$RemoveAccountRequestModelToJson(this);

  // Both fields are secrets (FR-037, research R19).
  @override
  String toString() => 'RemoveAccountRequestModel(…)';
}
