import 'package:json_annotation/json_annotation.dart';

part 'social_link_request_model.g.dart';

/// The body of `POST /api/Auth/social-link` (spec 009,
/// contracts/account-api.md): links a provider to the password account that
/// has the same email.
@JsonSerializable(createFactory: false, includeIfNull: false)
class SocialLinkRequestModel {
  /// Creates a [SocialLinkRequestModel].
  const SocialLinkRequestModel({
    required this.idToken,
    required this.password,
    this.email,
    this.deviceToken,
  });

  /// The provider's fresh Firebase ID token. Never stored or logged.
  final String idToken;

  /// The password of the account being linked, as typed.
  final String password;

  /// The account's email, sent only when the student typed one different
  /// from the provider's (A.23); left out otherwise.
  final String? email;

  /// The push address (FCM token); left out when null.
  final String? deviceToken;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$SocialLinkRequestModelToJson(this);

  // Every field is a secret or personal data (FR-037, research R19).
  @override
  String toString() => 'SocialLinkRequestModel(…)';
}
