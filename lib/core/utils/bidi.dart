/// Unicode bidi isolation for values shown inside text of the other
/// direction.
///
/// Flutter has no `<bdi>`. When a Latin name, a phone number or a fee sits
/// in an Arabic (RTL) paragraph, or an Arabic name in an English one, the
/// bidi algorithm resolves the value's neutral characters (spaces, `+`, `-`,
/// `.`) against the surrounding text, so the value can be reordered or can
/// drag punctuation next to it to the wrong side. The Unicode isolates
/// below give the value its own embedding level, which is what `<bdi>` does
/// in HTML.
///
/// Cairo has no glyphs for U+2066–U+2069. They still draw nothing: the
/// paragraph's bidi pass consumes them, and the shaper treats them as
/// default-ignorable (research R8, checked by width in `bidi_test.dart`).
library;

import 'package:flutter/painting.dart' show TextDirection;

/// U+2068 FIRST STRONG ISOLATE: the isolated text takes the direction of its
/// first strong character.
const String _firstStrongIsolate = '\u2068';

/// U+2066 LEFT-TO-RIGHT ISOLATE: the isolated text is always laid out LTR.
const String _leftToRightIsolate = '\u2066';

/// U+2069 POP DIRECTIONAL ISOLATE: closes either isolate.
const String _popDirectionalIsolate = '\u2069';

/// Wraps [text] in FSI … PDI so it keeps its own direction, whatever the
/// paragraph's direction is.
///
/// Use it for catalogue names (universities, programmes), which can be
/// English or Arabic regardless of the app's language. [text] is returned
/// unchanged inside the isolate; nothing is reformatted.
String isolate(String text) =>
    '$_firstStrongIsolate$text$_popDirectionalIsolate';

/// Wraps [text] in LRI … PDI so it is always laid out left to right.
///
/// Use it for values that read LTR in both languages: fees, phone numbers,
/// codes and file names. Without it, a phone number such as
/// `+20 100 123 4567` in an Arabic paragraph shows its digit groups in
/// reverse order, with the `+` at the far end. [text] is returned
/// unchanged inside the isolate; digits and separators stay as passed.
String ltr(String text) => '$_leftToRightIsolate$text$_popDirectionalIsolate';

final RegExp _letter = RegExp(r'\p{L}', unicode: true);

/// Hebrew, Arabic, Syriac, Thaana, N'Ko and Arabic presentation forms: the
/// right-to-left scripts Cairo and the catalogue can contain.
bool _isRtlRune(int rune) =>
    (rune >= 0x0590 && rune <= 0x08FF) ||
    (rune >= 0xFB1D && rune <= 0xFDFF) ||
    (rune >= 0xFE70 && rune <= 0xFEFF);

/// The direction of [text]'s first strong character, or null when it has none
/// (digits, punctuation, spaces or an empty string).
///
/// This is the paragraph direction the Unicode bidi algorithm would pick for
/// the text (rules P2/P3). Only letters are strong here, so the isolates and
/// marks that [isolate] and [ltr] add, digits and punctuation are skipped. It
/// does not look inside a wrapper: `ltr('جامعة')` still reports RTL.
TextDirection? contentDirection(String text) {
  for (final rune in text.runes) {
    if (!_letter.hasMatch(String.fromCharCode(rune))) continue;
    return _isRtlRune(rune) ? TextDirection.rtl : TextDirection.ltr;
  }
  return null;
}

final RegExp _isolateMarks = RegExp(r'[\u2066-\u2069]');

/// [text] without the isolate marks that [isolate] and [ltr] add.
///
/// Use it for a screen-reader label built from a wrapped string, so the
/// label reads "1 / 2" and never carries the control characters.
String withoutIsolates(String text) => text.replaceAll(_isolateMarks, '');
