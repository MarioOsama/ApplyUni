import 'package:formz/formz.dart';

/// Why a sign-in password can't be sent.
enum RequiredPasswordInputError {
  /// Nothing typed.
  empty,
}

/// The password on Sign in: required, and never trimmed, because spaces
/// may be part of it (research R10).
class RequiredPasswordInput
    extends FormzInput<String, RequiredPasswordInputError> {
  /// An untouched, empty password.
  const RequiredPasswordInput.pure([super.value = '']) : super.pure();

  /// A password the student has edited.
  const RequiredPasswordInput.dirty([super.value = '']) : super.dirty();

  @override
  RequiredPasswordInputError? validator(String value) =>
      value.isEmpty ? RequiredPasswordInputError.empty : null;
}
