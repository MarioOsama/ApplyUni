import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:json_annotation/json_annotation.dart';

part 'change_password_request_model.g.dart';

/// The body of `POST /api/Auth/change-password` (Swagger
/// `ChangePasswordRequest`; spec 004 contracts/recovery-api.md §1).
@JsonSerializable(createFactory: false, includeIfNull: true)
class ChangePasswordRequestModel {
  /// Creates a [ChangePasswordRequestModel].
  const ChangePasswordRequestModel({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  /// Builds the body from [params]. The confirmation is the new password
  /// again: the device has already checked that the two match.
  factory ChangePasswordRequestModel.fromParams(ChangePasswordParams params) =>
      ChangePasswordRequestModel(
        currentPassword: params.currentPassword,
        newPassword: params.newPassword,
        confirmPassword: params.newPassword,
      );

  /// The current password as typed.
  final String currentPassword;

  /// The new password as typed.
  final String newPassword;

  /// The confirmation, equal to [newPassword].
  final String confirmPassword;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$ChangePasswordRequestModelToJson(this);

  // Every field is a secret (FR-032).
  @override
  String toString() => 'ChangePasswordRequestModel(…)';
}
