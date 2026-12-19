/// Digit folding for text people type or paste in either language
/// (spec 004 research R8).
library;

// The zero of each digit set a phone keyboard can produce: Western,
// Arabic-Indic and Persian (Extended Arabic-Indic).
const List<int> _zeros = [0x30, 0x0660, 0x06F0];

/// The value 0–9 of [rune] when it is a Western, Arabic-Indic or Persian
/// digit, or null for anything else.
int? digitValue(int rune) {
  for (final zero in _zeros) {
    if (rune >= zero && rune <= zero + 9) return rune - zero;
  }
  return null;
}

/// [text] with every Arabic-Indic and Persian digit replaced by its
/// Western digit; everything else passes through unchanged.
///
/// The server and the input rules only understand `0`–`9`, while an Arabic
/// keyboard or a pasted email may produce ٤٨١ or ۴۸۱.
String westernDigits(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    final digit = digitValue(rune);
    if (digit == null) {
      out.writeCharCode(rune);
    } else {
      out.write(digit);
    }
  }
  return out.toString();
}
