import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:json_annotation/json_annotation.dart';

part 'reset_password_request_model.g.dart';

/// The body of `POST /api/Auth/reset-password` (Swagger
/// `ResetPasswordRequest`; spec 004 contracts/recovery-api.md §1).
@JsonSerializable(createFactory: false, includeIfNull: true)
class ResetPasswordRequestModel {
  /// Creates a [ResetPasswordRequestModel].
  const ResetPasswordRequestModel({
    required this.email,
    required this.otp,
    required this.newPassword,
    required this.confirmPassword,
  });

  /// Builds the body from [params]. The confirmation is the new password
  /// again: the device has already checked that the two match.
  factory ResetPasswordRequestModel.fromParams(ResetPasswordParams params) =>
      ResetPasswordRequestModel(
        email: params.email,
        otp: params.code,
        newPassword: params.newPassword,
        confirmPassword: params.newPassword,
      );

  /// The email the code was sent to, already normalised.
  final String email;

  /// The accepted code: 6 Western digits.
  final String otp;

  /// The new password as typed.
  final String newPassword;

  /// The confirmation, equal to [newPassword].
  final String confirmPassword;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$ResetPasswordRequestModelToJson(this);

  // Every field is personal data or a secret (FR-032).
  @override
  String toString() => 'ResetPasswordRequestModel(…)';
}
