import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/digits.dart';
import 'package:apply_uni_app/core/utils/phone_rules.dart';

/// The account's phone as the form's country and number (spec 006
/// Assumptions, FR-011).
///
/// - A value starting with "+" (what an account the app created reads back,
///   research R1) is split by its country code. Where countries share one,
///   the number's digits pick the country (`PhoneRules.splitInternational`).
/// - Any other value fills the number with its digits, a leading 0 dropped
///   as registration drops it, on Egypt (+20).
/// - No phone: an empty number on Egypt.
///
/// It reads no list, so it never has to wait for the countries to load.
({String iso, String digits}) splitAccountPhone(String? value) {
  final phone = value?.trim() ?? '';
  final split = PhoneRules.splitInternational(phone);
  if (split != null) return (iso: split.iso, digits: split.national);
  final digits = _digitsOf(phone);
  return (
    iso: CountryCatalog.defaultIso,
    digits: digits.startsWith('0') ? digits.substring(1) : digits,
  );
}

// Only the digits, folded to Western ones.
String _digitsOf(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    final digit = digitValue(rune);
    if (digit != null) out.write(digit);
  }
  return out.toString();
}
