import 'package:json_annotation/json_annotation.dart';

part 'social_login_request_model.g.dart';

/// The body of `POST /api/Auth/social-login` (spec 009,
/// contracts/account-api.md).
@JsonSerializable(createFactory: false, includeIfNull: false)
class SocialLoginRequestModel {
  /// Creates a [SocialLoginRequestModel].
  const SocialLoginRequestModel({required this.idToken, this.deviceToken});

  /// The provider's fresh Firebase ID token. Never stored or logged.
  final String idToken;

  /// The push address (FCM token) this phone gets pushes at; left out when
  /// null, as in `LoginRequestModel` (spec 008 FR-027).
  final String? deviceToken;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$SocialLoginRequestModelToJson(this);

  // The ID token and the push address are secrets (FR-037, research R19).
  @override
  String toString() => 'SocialLoginRequestModel(…)';
}
