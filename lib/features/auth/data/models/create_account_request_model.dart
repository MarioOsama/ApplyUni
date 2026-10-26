import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_account_request_model.g.dart';

/// The body of `POST /api/Auth/create` (Swagger `AddUserExternalDto`).
///
/// The schema has `additionalProperties: false`, so this sends exactly its
/// seven keys and nothing else.
@JsonSerializable(createFactory: false, includeIfNull: true)
class CreateAccountRequestModel {
  /// Creates a [CreateAccountRequestModel].
  const CreateAccountRequestModel({
    required this.email,
    required this.userName,
    required this.firstName,
    required this.lastName,
    required this.password,
    required this.phoneNumber,
    this.userType = studentUserType,
  });

  /// Builds the body from [params]. The username is the email: the design
  /// has no username field, and the server accepts an email there
  /// (research R3).
  factory CreateAccountRequestModel.fromParams(CreateAccountParams params) =>
      CreateAccountRequestModel(
        email: params.email,
        userName: params.email,
        firstName: params.firstName,
        lastName: params.lastName,
        password: params.password,
        phoneNumber: params.phoneE164,
      );

  /// The `userType` of a student account; V1 creates no other kind.
  static const int studentUserType = 2;

  /// The email, already normalised.
  final String email;

  /// The username: the same normalised email.
  final String userName;

  /// The first name, trimmed.
  final String firstName;

  /// The last name, trimmed.
  final String lastName;

  /// The password as typed.
  final String password;

  /// The phone number in E.164 form.
  final String phoneNumber;

  /// Always [studentUserType].
  final int userType;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$CreateAccountRequestModelToJson(this);

  // Every field but userType is personal data or a secret (FR-037).
  @override
  String toString() => 'CreateAccountRequestModel(…)';
}
