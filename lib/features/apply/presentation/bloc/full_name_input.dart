import 'package:formz/formz.dart';

/// Why the application's full name can't be sent (AP.8).
enum FullNameInputError {
  /// Nothing typed, or only spaces.
  empty,

  /// Longer than [FullNameInput.maxLength] once trimmed.
  tooLong,
}

/// The full name on the application form (spec 006 FR-012, research R12):
/// required after trimming, at most [maxLength] characters, in any script.
///
/// 101 fits two of registration's 50-character names and the space between
/// them, so an account's own name is always accepted (spec Assumptions).
class FullNameInput extends FormzInput<String, FullNameInputError> {
  /// An untouched name: [value] as filled in.
  const FullNameInput.pure([super.value = '']) : super.pure();

  /// A name the student has edited.
  const FullNameInput.dirty([super.value = '']) : super.dirty();

  /// The longest name the app sends.
  static const int maxLength = 101;

  /// The value without its outer spaces, as the server receives it.
  String get trimmed => value.trim();

  @override
  FullNameInputError? validator(String value) {
    final name = value.trim();
    if (name.isEmpty) return FullNameInputError.empty;
    // UTF-16 code units, as the server (.NET) counts a string's length.
    if (name.length > maxLength) return FullNameInputError.tooLong;
    return null;
  }

  // The name is personal data (FR-033).
  @override
  String toString() => 'FullNameInput(…)';
}
