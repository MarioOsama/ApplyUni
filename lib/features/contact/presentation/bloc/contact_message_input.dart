import 'package:formz/formz.dart';

/// Why the message on Contact us can't be sent (spec 009 data-model §8).
enum ContactMessageInputError {
  /// Nothing typed, or only spaces and line breaks.
  empty,

  /// Longer than [ContactMessageInput.maxLength] once trimmed.
  tooLong,
}

/// The message on Contact us: required after trimming, at most [maxLength]
/// characters (the counter under the field counts the typed text). The
/// limit is the app's own (research R11).
class ContactMessageInput extends FormzInput<String, ContactMessageInputError> {
  /// An untouched message: [value] as filled in.
  const ContactMessageInput.pure([super.value = '']) : super.pure();

  /// A message the student has edited.
  const ContactMessageInput.dirty([super.value = '']) : super.dirty();

  /// The longest message the app sends.
  static const int maxLength = 500;

  /// The value without its outer spaces, as the server receives it.
  String get trimmed => value.trim();

  @override
  ContactMessageInputError? validator(String value) {
    final text = value.trim();
    if (text.isEmpty) return ContactMessageInputError.empty;
    // UTF-16 code units, as the server (.NET) counts a string's length.
    if (text.length > maxLength) return ContactMessageInputError.tooLong;
    return null;
  }

  // The message is personal data (FR-062).
  @override
  String toString() => 'ContactMessageInput(…)';
}
