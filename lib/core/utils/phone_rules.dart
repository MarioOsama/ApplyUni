import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// Phone number checks for a number typed under a chosen country code
/// (spec 003 research R8), over `phone_numbers_parser`'s metadata.
///
/// The input may use Western, Arabic-Indic or Persian digits, spaces,
/// dashes, dots and brackets. A national trunk prefix (Egypt's leading 0)
/// is dropped, and a pasted `+20 …` or `0020 …` is recognised rather than
/// doubled. A number pasted with another country's code (`+971 …` while
/// Egypt is chosen) is invalid: the student picks that country instead.
/// Any type of number is accepted, not only mobiles.
abstract final class PhoneRules {
  // What a typed number may contain; letters and other symbols fail, since
  // the parser would silently drop them.
  static final RegExp _allowed = RegExp(
    r'^\+?[\p{Nd}\s\-.()]*$',
    unicode: true,
  );

  /// The dialling code of the country with ISO code [iso], without its `+`,
  /// such as `20` for `EG`.
  static String dialCodeOf(String iso) =>
      PhoneNumber(isoCode: IsoCode.values.byName(iso), nsn: '').countryCode;

  /// Whether [input] is a valid number for the country [iso].
  static bool isValid(String iso, String input) =>
      _parse(iso, input)?.isValid() ?? false;

  /// [input] in E.164 form, such as `+201012345678`, or null when it is
  /// not a valid number for [iso].
  static String? toE164(String iso, String input) {
    final number = _parse(iso, input);
    return number != null && number.isValid() ? number.international : null;
  }

  /// [input] written for reading, as `+20 10 12345678`: the code, then the
  /// national number grouped as its country writes it; null when it is not
  /// a valid number for [iso] (spec 006, AP.9).
  static String? display(String iso, String input) {
    final number = _parse(iso, input);
    if (number == null || !number.isValid()) return null;
    return '+${number.countryCode} ${number.formatNsn()}';
  }

  /// [input], a number written with `+` and its country code such as
  /// `+201012345678`, split into its country's ISO code and the national
  /// number (`EG`, `1012345678`), or null when it has no `+` or no known
  /// country code.
  ///
  /// Where countries share a code (`+1`, `+7`, `+44`), the parser's
  /// metadata picks the one the number belongs to, falling back to that
  /// code's main country. The number need not be valid: an account's phone
  /// is split as registered (spec 006 FR-011).
  static ({String iso, String national})? splitInternational(String input) {
    final text = input.trim();
    if (!text.startsWith('+') || !_allowed.hasMatch(text)) return null;
    try {
      final number = PhoneNumber.parse(text);
      return (iso: number.isoCode.name, national: number.nsn);
    } on PhoneNumberException {
      return null;
    }
  }

  /// How many digits [input] has once written with its country code, as
  /// E.164 counts them (at most 15). A number that can't be read counts
  /// its typed digits plus the code.
  static int digitCountWithCode(String iso, String input) {
    final number = _parse(iso, input);
    if (number != null) return number.countryCode.length + number.nsn.length;
    final typed = RegExp(r'\p{Nd}', unicode: true).allMatches(input).length;
    return dialCodeOf(iso).length + typed;
  }

  static PhoneNumber? _parse(String iso, String input) {
    final text = input.trim();
    if (text.isEmpty || !_allowed.hasMatch(text)) return null;
    final country = IsoCode.values.byName(iso);
    try {
      // As the caller's country, so a pasted international prefix is read
      // as one; a national number is then read as this country's.
      final number = PhoneNumber.parse(text, callerCountry: country);
      return number.countryCode == dialCodeOf(iso) ? number : null;
    } on PhoneNumberException {
      return null;
    }
  }
}
