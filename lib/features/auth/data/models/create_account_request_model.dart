import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_account_request_model.g.dart';

/// The body of `POST /api/Auth/create` (Swagger `AddUserExternalDto`).
///
/// The schema has `additionalProperties: false`, so this sends only its
/// own keys. A password account sends the seven of spec 003; a provider
/// account (spec 009) sends `idToken` instead of `password`, and either may
/// add `deviceToken` (spec 009 research R9).
@JsonSerializable(createFactory: false, includeIfNull: true)
class CreateAccountRequestModel {
  /// Creates a [CreateAccountRequestModel].
  const CreateAccountRequestModel({
    required this.email,
    required this.userName,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    this.password,
    this.idToken,
    this.deviceToken,
    this.userType = studentUserType,
  }) : assert(
         (password == null) != (idToken == null),
         'Send a password or an idToken, exactly one',
       );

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

  /// Builds the body of an account created from a provider sign-in (spec
  /// 009): the provider's [idToken] in place of a password, with the names,
  /// [email] (also the username) and [phoneNumber] the student confirmed.
  factory CreateAccountRequestModel.withIdToken({
    required String email,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String idToken,
    String? deviceToken,
  }) => CreateAccountRequestModel(
    email: email,
    userName: email,
    firstName: firstName,
    lastName: lastName,
    phoneNumber: phoneNumber,
    idToken: idToken,
    deviceToken: deviceToken,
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

  /// The password as typed; null for a provider account ([idToken]).
  @JsonKey(includeIfNull: false)
  final String? password;

  /// The provider's fresh Firebase ID token; null for a password account.
  @JsonKey(includeIfNull: false)
  final String? idToken;

  /// The push address (FCM token); left out when null.
  @JsonKey(includeIfNull: false)
  final String? deviceToken;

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
