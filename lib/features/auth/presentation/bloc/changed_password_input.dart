import 'package:apply_uni_app/features/auth/presentation/bloc/new_password_input.dart';
import 'package:formz/formz.dart';

/// Why a new password on Change password can't be used (data-model §9).
enum ChangedPasswordInputError {
  /// Shorter than [NewPasswordInput.minLength], including empty.
  tooShort,

  /// Long enough, but missing a [PasswordRule] other than the length.
  weak,

  /// Longer than [NewPasswordInput.maxLength].
  tooLong,

  /// The same as the current password (FR-022).
  sameAsCurrent,
}

/// The new password on Change password (A.15): [NewPasswordInput]'s rules,
/// and different from [current], so it is refused before anything is sent
/// (FR-022).
///
/// The rules come first: a password that breaks one shows that rule's
/// message, even when it also equals the current one.
class ChangedPasswordInput
    extends FormzInput<String, ChangedPasswordInputError> {
  /// An untouched, empty new password, to differ from [current].
  const ChangedPasswordInput.pure({this.current = ''}) : super.pure('');

  /// A new password the student has edited, to differ from [current].
  const ChangedPasswordInput.dirty({
    required this.current,
    String value = '',
  }) : super.dirty(value);

  /// The current password, as typed in its field.
  final String current;

  /// Whether the value meets [rule], for the checklist under the field.
  bool meets(PasswordRule rule) => rule.isMetBy(value);

  /// This password checked against a new [current], keeping whether the
  /// student has edited it, so the check follows the current field.
  ChangedPasswordInput against(String current) => isPure
      ? ChangedPasswordInput.pure(current: current)
      : ChangedPasswordInput.dirty(current: current, value: value);

  @override
  ChangedPasswordInputError? validator(String value) {
    final rules = NewPasswordInput.dirty(value).error;
    return switch (rules) {
      NewPasswordInputError.tooShort => ChangedPasswordInputError.tooShort,
      NewPasswordInputError.weak => ChangedPasswordInputError.weak,
      NewPasswordInputError.tooLong => ChangedPasswordInputError.tooLong,
      null when value == current => ChangedPasswordInputError.sameAsCurrent,
      null => null,
    };
  }

  // FormzInput compares the value only; the same password against a
  // different current one is a different input.
  @override
  bool operator ==(Object other) =>
      other is ChangedPasswordInput &&
      super == other &&
      other.current == current;

  @override
  int get hashCode => Object.hash(super.hashCode, current);
}
