import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:json_annotation/json_annotation.dart';

part 'verify_otp_request_model.g.dart';

/// The body of `POST /api/Auth/verify-otp` (Swagger `VerifyOtpRequest`;
/// spec 004 contracts/recovery-api.md §1).
@JsonSerializable(createFactory: false, includeIfNull: true)
class VerifyOtpRequestModel {
  /// Creates a [VerifyOtpRequestModel].
  const VerifyOtpRequestModel({required this.email, required this.otp});

  /// Builds the body from [params].
  factory VerifyOtpRequestModel.fromParams(VerifyCodeParams params) =>
      VerifyOtpRequestModel(email: params.email, otp: params.code);

  /// The email the code was sent to, already normalised.
  final String email;

  /// The code: 6 Western digits.
  final String otp;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$VerifyOtpRequestModelToJson(this);

  // The email and the code must never reach a log (FR-032).
  @override
  String toString() => 'VerifyOtpRequestModel(…)';
}
