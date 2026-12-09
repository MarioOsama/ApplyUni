import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'login_user_model.freezed.dart';
part 'login_user_model.g.dart';

/// `data.user` of the sign-in reply (captured 2026-10-26,
/// `test/fixtures/api/auth/login_success_200.json`).
///
/// [role] and [referralCode] are parsed so the shape is checked, but they
/// don't reach the app. [phoneNumber] pre-fills spec 006's application
/// form.
@Freezed(toJson: false, toStringOverride: false)
abstract class LoginUserModel with _$LoginUserModel {
  /// Creates a [LoginUserModel].
  const factory LoginUserModel({
    required String id,
    required String role,
    required String firstName,
    required String lastName,
    required String email,
    String? phoneNumber,
    String? referralCode,
  }) = _LoginUserModel;

  const LoginUserModel._();

  /// Parses `data.user`.
  factory LoginUserModel.fromJson(Map<String, dynamic> json) =>
      _$LoginUserModelFromJson(json);

  /// The student, with trimmed names, a trimmed, lower-cased email, the
  /// phone trimmed (blank reads as none) and [id] as its user id.
  /// [hasPassword] comes from the reply's `data`, beside `user`.
  Student toEntity({bool hasPassword = true}) => Student(
    firstName: firstName.trim(),
    lastName: lastName.trim(),
    email: email.trim().toLowerCase(),
    phoneNumber: _blankToNull(phoneNumber),
    userId: id,
    hasPassword: hasPassword,
  );

  static String? _blankToNull(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  // Every field is personal data (FR-037).
  @override
  String toString() => 'LoginUserModel(…)';
}
