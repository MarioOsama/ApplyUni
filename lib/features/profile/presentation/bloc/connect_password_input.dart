import 'package:formz/formz.dart';

/// Why the password of the connect sheet can't be sent.
enum ConnectPasswordInputError {
  /// Nothing typed.
  empty,
}

/// The ApplyUni password asked once before a provider is connected (ST.5):
/// required, and never trimmed, because spaces may be part of it.
///
/// The same rule as Sign in's password; it is a class of its own because
/// features don't import each other's presentation layer (CLAUDE.md §4).
class ConnectPasswordInput
    extends FormzInput<String, ConnectPasswordInputError> {
  /// An untouched, empty password.
  const ConnectPasswordInput.pure([super.value = '']) : super.pure();

  /// A password the student has edited.
  const ConnectPasswordInput.dirty([super.value = '']) : super.dirty();

  @override
  ConnectPasswordInputError? validator(String value) =>
      value.isEmpty ? ConnectPasswordInputError.empty : null;
}
