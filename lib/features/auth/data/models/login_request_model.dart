import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:json_annotation/json_annotation.dart';

part 'login_request_model.g.dart';

/// The body of `POST /api/Auth/login` (Swagger `LoginRequest`).
@JsonSerializable(createFactory: false, includeIfNull: true)
class LoginRequestModel {
  /// Creates a [LoginRequestModel].
  const LoginRequestModel({
    required this.email,
    required this.password,
    this.deviceToken,
  });

  /// Builds the body from [params], carrying [deviceToken] (the push
  /// address, spec 008) when one is ready.
  factory LoginRequestModel.fromParams(
    SignInParams params, {
    String? deviceToken,
  }) => LoginRequestModel(
    email: params.email,
    password: params.password,
    deviceToken: deviceToken,
  );

  /// The email, already normalised.
  final String email;

  /// The password as typed.
  final String password;

  /// The push address (FCM token) this phone gets pushes at; left out of the
  /// body when null, which is a sign-in without one (spec 008 FR-027).
  @JsonKey(includeIfNull: false)
  final String? deviceToken;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$LoginRequestModelToJson(this);

  // The email and the password must never reach a log (FR-037).
  @override
  String toString() => 'LoginRequestModel(…)';
}
