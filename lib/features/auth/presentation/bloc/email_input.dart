import 'package:formz/formz.dart';

/// Why an email can't be sent (data-model §8).
enum EmailInputError {
  /// Nothing typed, or only spaces.
  empty,

  /// Not shaped like `local@domain.tld`.
  invalid,

  /// Longer than [EmailInput.maxLength] once trimmed.
  tooLong,
}

/// The email on Sign in and Create account (research R10).
///
/// The raw value is what the student typed; [normalized] is what is
/// validated and sent.
class EmailInput extends FormzInput<String, EmailInputError> {
  /// An untouched, empty email.
  const EmailInput.pure([super.value = '']) : super.pure();

  /// An email the student has edited.
  const EmailInput.dirty([super.value = '']) : super.dirty();

  /// The longest address RFC 5321 allows in a path.
  static const int maxLength = 254;

  // Deliberately loose: one @, no spaces, a dot in the domain. The server
  // has the last word; this only catches typos before a request.
  static final RegExp _shape = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  /// The value trimmed and lower-cased, as the server receives it.
  String get normalized => value.trim().toLowerCase();

  @override
  EmailInputError? validator(String value) {
    final email = value.trim();
    if (email.isEmpty) return EmailInputError.empty;
    if (email.length > maxLength) return EmailInputError.tooLong;
    // ASCII only, so an address typed with an Arabic keyboard is caught
    // here rather than rejected by the server.
    if (!_shape.hasMatch(email) || email.runes.any((r) => r > 0x7F)) {
      return EmailInputError.invalid;
    }
    return null;
  }
}
