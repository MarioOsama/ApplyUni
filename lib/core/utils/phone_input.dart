import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/phone_rules.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';

/// A phone number as typed: the chosen country and the digits.
class PhoneValue extends Equatable {
  /// Creates a [PhoneValue] for [iso], such as `EG`, holding [digits] as
  /// typed.
  const PhoneValue({this.iso = CountryCatalog.defaultIso, this.digits = ''});

  /// The chosen country's ISO code.
  final String iso;

  /// The number as typed, without the country code.
  final String digits;

  @override
  List<Object?> get props => [iso, digits];

  // The number is personal data (FR-037).
  @override
  String toString() => 'PhoneValue($iso, …)';
}

/// Why a phone number can't be sent (data-model §8).
enum PhoneInputError {
  /// Nothing typed.
  empty,

  /// Not a number of the chosen country (research R8).
  invalid,

  /// More than [PhoneInput.maxDigits] digits with the country code.
  tooLong,
}

/// The phone number on Create account (research R10).
class PhoneInput extends FormzInput<PhoneValue, PhoneInputError> {
  /// An untouched number on Egypt (+20).
  const PhoneInput.pure([super.value = const PhoneValue()]) : super.pure();

  /// A number the student has edited, or whose country they changed.
  const PhoneInput.dirty([super.value = const PhoneValue()]) : super.dirty();

  /// E.164's limit: 15 digits including the country code.
  static const int maxDigits = 15;

  /// The number in E.164 form, as the server receives it, or null while it
  /// is invalid.
  String? get e164 => PhoneRules.toE164(value.iso, value.digits);

  @override
  PhoneInputError? validator(PhoneValue value) {
    if (value.digits.trim().isEmpty) return PhoneInputError.empty;
    // Before "invalid", so a long number says what is wrong with it.
    if (PhoneRules.digitCountWithCode(value.iso, value.digits) > maxDigits) {
      return PhoneInputError.tooLong;
    }
    if (!PhoneRules.isValid(value.iso, value.digits)) {
      return PhoneInputError.invalid;
    }
    return null;
  }
}
