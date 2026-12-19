import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_account_response_model.freezed.dart';
part 'create_account_response_model.g.dart';

/// `data` of the Create account reply (captured 2026-10-26,
/// `test/fixtures/api/auth/create_success_200.json`).
///
/// It holds no session: the session comes from the sign-in that follows
/// (research R3). It is parsed only to check the reply.
@Freezed(toJson: false, toStringOverride: false)
abstract class CreateAccountResponseModel with _$CreateAccountResponseModel {
  /// Creates a [CreateAccountResponseModel].
  const factory CreateAccountResponseModel({
    required String id,
    required String userName,
    required String email,
  }) = _CreateAccountResponseModel;

  const CreateAccountResponseModel._();

  /// Parses `data`.
  factory CreateAccountResponseModel.fromJson(Map<String, dynamic> json) =>
      _$CreateAccountResponseModelFromJson(json);

  // The username and the email are personal data (FR-037).
  @override
  String toString() => 'CreateAccountResponseModel(…)';
}
