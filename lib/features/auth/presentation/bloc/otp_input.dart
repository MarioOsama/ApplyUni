import 'package:apply_uni_app/core/utils/digits.dart';
import 'package:formz/formz.dart';

/// Why a reset code can't be checked yet (data-model §9).
enum OtpInputError {
  /// No digit entered.
  empty,

  /// Not exactly [OtpInput.length] digits.
  incomplete,
}

/// The emailed reset code (research R8): exactly [length] digits, which may
/// be typed or pasted in Arabic-Indic or Persian digits.
///
/// The raw value is what the code field holds; [normalized] is what is
/// validated and sent.
class OtpInput extends FormzInput<String, OtpInputError> {
  /// An untouched, empty code.
  const OtpInput.pure([super.value = '']) : super.pure();

  /// A code the student has entered.
  const OtpInput.dirty([super.value = '']) : super.dirty();

  /// How many digits the server's codes have (research R1).
  static const int length = 6;

  static final RegExp _code = RegExp('^[0-9]{$length}\$');

  /// The value with every digit in Western form, as the server receives it.
  String get normalized => westernDigits(value);

  @override
  OtpInputError? validator(String value) {
    final code = westernDigits(value);
    if (code.isEmpty) return OtpInputError.empty;
    return _code.hasMatch(code) ? null : OtpInputError.incomplete;
  }
}
