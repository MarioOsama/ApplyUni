import 'package:apply_uni_app/core/utils/digits.dart';
import 'package:flutter/services.dart';

/// Keeps a code field to at most [length] Western digits (spec 004
/// FR-005, FR-006).
///
/// - A single character typed is kept only when it is a digit (Arabic-Indic
///   and Persian digits become Western ones) and the code isn't full.
/// - Several characters arriving at once are a paste or the platform's
///   one-time-code autofill. They **replace** the code when they hold
///   exactly [length] digits, spaces, dashes and the like dropped, so
///   "481 516", "481-516" and "٤٨١٥١٦" all fill the field (US2 scenario 3,
///   Maro, 2026-10-28).
/// - Failing that, they are kept when the field's whole new text holds
///   exactly [length] digits: an autofill that sets the field to "481516"
///   after "481" was typed only adds "516" (Maro, 2026-10-29). Anything else
///   changes nothing.
/// - Deleting is always allowed.
///
/// The caret stays at the end: the field is drawn as boxes, so there is no
/// position inside it to edit.
class OtpInputFormatter extends TextInputFormatter {
  /// Creates the formatter for a code of [length] digits.
  const OtpInputFormatter(this.length);

  /// The number of digits in a code.
  final int length;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final before = oldValue.text;
    final after = newValue.text;
    final inserted = _insertedText(before, after);

    if (inserted.isEmpty) {
      // A deletion: what is left is already digits.
      return _collapsed(digitsOf(after));
    }
    if (inserted.runes.length > 1) {
      final pasted = digitsOf(inserted);
      if (pasted.length == length) return _collapsed(pasted);
      final whole = digitsOf(after);
      return whole.length == length ? _collapsed(whole) : oldValue;
    }
    final digits = digitsOf(after);
    final typedDigit = digitsOf(inserted).isNotEmpty;
    if (!typedDigit || digits.length > length) return oldValue;
    return _collapsed(digits);
  }

  /// [text] reduced to its digits, folded to `0`–`9`.
  static String digitsOf(String text) {
    final out = StringBuffer();
    for (final rune in text.runes) {
      final digit = digitValue(rune);
      if (digit != null) out.write(digit);
    }
    return out.toString();
  }

  // What [after] adds to [before]: the middle left once their shared start
  // and end are cut off.
  static String _insertedText(String before, String after) {
    var start = 0;
    final shorter = before.length < after.length ? before.length : after.length;
    while (start < shorter && before[start] == after[start]) {
      start++;
    }
    var end = 0;
    while (end < shorter - start &&
        before[before.length - 1 - end] == after[after.length - 1 - end]) {
      end++;
    }
    return after.substring(start, after.length - end);
  }

  static TextEditingValue _collapsed(String text) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );
}
