import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:json_annotation/json_annotation.dart';

part 'forgot_password_request_model.g.dart';

/// The body of `POST /api/Auth/forgot-password` (Swagger
/// `ForgotPasswordRequest`; spec 004 contracts/recovery-api.md §1).
@JsonSerializable(createFactory: false, includeIfNull: true)
class ForgotPasswordRequestModel {
  /// Creates a [ForgotPasswordRequestModel].
  const ForgotPasswordRequestModel({required this.email});

  /// Builds the body from [params].
  factory ForgotPasswordRequestModel.fromParams(RequestCodeParams params) =>
      ForgotPasswordRequestModel(email: params.email);

  /// The email, already normalised.
  final String email;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$ForgotPasswordRequestModelToJson(this);

  // The email must never reach a log (FR-032).
  @override
  String toString() => 'ForgotPasswordRequestModel(…)';
}
