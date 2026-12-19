import 'package:apply_uni_app/features/auth/data/datasources/jwt_claims.dart';
import 'package:apply_uni_app/features/auth/data/models/login_user_model.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'login_response_model.freezed.dart';
part 'login_response_model.g.dart';

/// `data` of the sign-in reply (captured 2026-10-26,
/// `test/fixtures/api/auth/login_success_200.json`).
@Freezed(toJson: false, toStringOverride: false)
abstract class LoginResponseModel with _$LoginResponseModel {
  /// Creates a [LoginResponseModel].
  const factory LoginResponseModel({
    required String token,
    required LoginUserModel user,
    DateTime? expiration,
    // Missing on replies from before spec 009: such an account has a
    // password (research R3).
    @Default(true) bool hasPassword,
  }) = _LoginResponseModel;

  const LoginResponseModel._();

  /// Parses `data`. [expiration] keeps its offset, so it is read as UTC.
  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseModelFromJson(json);

  /// The session. Its expiry is [expiration], or the token's `exp` claim
  /// when the reply has none, or unknown when neither can be read
  /// (research R4, FR-021).
  Session toEntity() => Session(
    token: token,
    userId: user.id,
    expiresAt: expiration?.toUtc() ?? readExpiry(token),
    student: user.toEntity(hasPassword: hasPassword),
  );

  // The token and the user are secrets and personal data (FR-037).
  @override
  String toString() => 'LoginResponseModel(…)';
}
