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

  /// Builds the body from [params]. The device token stays `null` until
  /// spec 009 registers push (FR-015).
  factory LoginRequestModel.fromParams(SignInParams params) =>
      LoginRequestModel(email: params.email, password: params.password);

  /// The email, already normalised.
  final String email;

  /// The password as typed.
  final String password;

  /// The push token; always sent, as `null` in spec 003.
  final String? deviceToken;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$LoginRequestModelToJson(this);

  // The email and the password must never reach a log (FR-037).
  @override
  String toString() => 'LoginRequestModel(…)';
}
