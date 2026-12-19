import 'package:formz/formz.dart';

/// Why a password confirmation can't be used (data-model §9).
enum ConfirmedPasswordInputError {
  /// Nothing typed.
  empty,

  /// Not the same as the password it confirms.
  mismatch,
}

/// The second password field on Reset and Change password (FR-012): it
/// must equal [password], character for character, spaces included.
class ConfirmedPasswordInput
    extends FormzInput<String, ConfirmedPasswordInputError> {
  /// An untouched, empty confirmation of [password].
  const ConfirmedPasswordInput.pure({this.password = ''}) : super.pure('');

  /// A confirmation the student has edited, of [password].
  const ConfirmedPasswordInput.dirty({
    required this.password,
    String value = '',
  }) : super.dirty(value);

  /// The password this field must match.
  final String password;

  /// This confirmation checked against a new [password], keeping whether
  /// the student has edited it, so the match follows the first field.
  ConfirmedPasswordInput against(String password) => isPure
      ? ConfirmedPasswordInput.pure(password: password)
      : ConfirmedPasswordInput.dirty(password: password, value: value);

  @override
  ConfirmedPasswordInputError? validator(String value) {
    if (value.isEmpty) return ConfirmedPasswordInputError.empty;
    return value == password ? null : ConfirmedPasswordInputError.mismatch;
  }

  // FormzInput compares the value only; two confirmations of different
  // passwords are different inputs.
  @override
  bool operator ==(Object other) =>
      other is ConfirmedPasswordInput &&
      super == other &&
      other.password == password;

  @override
  int get hashCode => Object.hash(super.hashCode, password);
}
