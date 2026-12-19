import 'package:formz/formz.dart';

/// Why a new password can't be used (data-model §8).
enum NewPasswordInputError {
  /// Shorter than [NewPasswordInput.minLength], including empty.
  tooShort,

  /// Long enough, but missing a [PasswordRule] other than the length.
  weak,

  /// Longer than [NewPasswordInput.maxLength].
  tooLong,
}

/// What the server asks of a new password: ASP.NET Identity's default
/// rules, found on 2026-10-27 (`api-samples-2026-10-27-password.json`).
///
/// The checks are the server's own: a digit is `0`–`9` and the letters are
/// ASCII, so Eastern Arabic digits don't count as digits, and anything that
/// isn't an ASCII letter or digit, a space or an Arabic letter included,
/// counts as a symbol.
enum PasswordRule {
  /// At least [NewPasswordInput.minLength] characters.
  length,

  /// An upper-case letter, `A`–`Z`.
  upperCase,

  /// A lower-case letter, `a`–`z`.
  lowerCase,

  /// A digit, `0`–`9`.
  digit,

  /// Any character that isn't an ASCII letter or digit.
  symbol;

  /// Whether [password] meets this rule.
  bool isMetBy(String password) => switch (this) {
    length => password.length >= NewPasswordInput.minLength,
    upperCase => password.codeUnits.any(_isUpper),
    lowerCase => password.codeUnits.any(_isLower),
    digit => password.codeUnits.any(_isDigit),
    symbol => password.codeUnits.any(
      (c) => !_isUpper(c) && !_isLower(c) && !_isDigit(c),
    ),
  };

  static bool _isUpper(int c) => c >= 0x41 && c <= 0x5A;
  static bool _isLower(int c) => c >= 0x61 && c <= 0x7A;
  static bool _isDigit(int c) => c >= 0x30 && c <= 0x39;
}

/// The password on Create account (research R10): 6 to 100 characters
/// meeting every [PasswordRule], never trimmed, because spaces may be part
/// of it.
class NewPasswordInput extends FormzInput<String, NewPasswordInputError> {
  /// An untouched, empty password.
  const NewPasswordInput.pure([super.value = '']) : super.pure();

  /// A password the student has edited.
  const NewPasswordInput.dirty([super.value = '']) : super.dirty();

  /// The shortest password the server accepts.
  static const int minLength = 6;

  /// The longest password the app sends.
  static const int maxLength = 100;

  /// Whether the value meets [rule], for the checklist under the field.
  bool meets(PasswordRule rule) => rule.isMetBy(value);

  @override
  NewPasswordInputError? validator(String value) {
    final length = value.length;
    if (length < minLength) return NewPasswordInputError.tooShort;
    if (length > maxLength) return NewPasswordInputError.tooLong;
    if (!PasswordRule.values.every((rule) => rule.isMetBy(value))) {
      return NewPasswordInputError.weak;
    }
    return null;
  }
}
