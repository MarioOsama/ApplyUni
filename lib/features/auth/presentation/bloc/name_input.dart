import 'package:formz/formz.dart';

/// Why a first or last name can't be sent (data-model §8).
enum NameInputError {
  /// Nothing typed, or only spaces.
  empty,

  /// Longer than [NameInput.maxLength] once trimmed.
  tooLong,
}

/// A first or last name on Create account (research R10): required after
/// trimming, at most [maxLength] characters, in any script, so
/// "Al-Sayed", "O'Brien" and "ليلى" are all valid.
class NameInput extends FormzInput<String, NameInputError> {
  /// An untouched, empty name.
  const NameInput.pure([super.value = '']) : super.pure();

  /// A name the student has edited.
  const NameInput.dirty([super.value = '']) : super.dirty();

  /// The longest name the app sends.
  static const int maxLength = 50;

  /// The value without its outer spaces, as the server receives it.
  String get trimmed => value.trim();

  @override
  NameInputError? validator(String value) {
    final name = value.trim();
    if (name.isEmpty) return NameInputError.empty;
    // UTF-16 code units, as the server (.NET) counts a string's length.
    if (name.length > maxLength) return NameInputError.tooLong;
    return null;
  }
}
