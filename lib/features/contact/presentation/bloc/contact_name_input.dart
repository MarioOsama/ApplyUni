import 'package:formz/formz.dart';

/// Why the name on Contact us can't be sent (spec 009 data-model §8).
enum ContactNameInputError {
  /// Nothing typed, or only spaces.
  empty,

  /// Longer than [ContactNameInput.maxLength] once trimmed.
  tooLong,
}

/// The name on Contact us: required after trimming, at most [maxLength]
/// characters, in any script. The limit is the app's own; the server shows
/// none (research R11).
class ContactNameInput extends FormzInput<String, ContactNameInputError> {
  /// An untouched name: [value] as filled in.
  const ContactNameInput.pure([super.value = '']) : super.pure();

  /// A name the student has edited.
  const ContactNameInput.dirty([super.value = '']) : super.dirty();

  /// The longest name the app sends.
  static const int maxLength = 100;

  /// The value without its outer spaces, as the server receives it.
  String get trimmed => value.trim();

  @override
  ContactNameInputError? validator(String value) {
    final name = value.trim();
    if (name.isEmpty) return ContactNameInputError.empty;
    // UTF-16 code units, as the server (.NET) counts a string's length.
    if (name.length > maxLength) return ContactNameInputError.tooLong;
    return null;
  }

  // The name is personal data (FR-062).
  @override
  String toString() => 'ContactNameInput(…)';
}
