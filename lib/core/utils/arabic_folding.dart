/// Text folding for matching and sorting names the way people read them
/// (spec 003 research R8).
library;

// Hamza and madda forms of alef that a search typed without them must find.
const Map<String, String> _arabicLetters = {
  'أ': 'ا',
  'إ': 'ا',
  'آ': 'ا',
  'ٱ': 'ا',
  'ى': 'ي',
  'ة': 'ه',
};

const String _tatweel = 'ـ';

// Harakat (fathatan to sukun and the extended marks) and the superscript
// alef: they don't change which word it is.
bool _isArabicMark(int rune) =>
    (rune >= 0x064B && rune <= 0x065F) || rune == 0x0670;

/// [text] with Arabic spelling variants folded together, for search:
/// أ إ آ ٱ → ا, ى → ي, ة → ه, and tatweel and diacritics removed.
///
/// Other text passes through unchanged, so it can be applied to any name.
String foldArabic(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    if (char == _tatweel || _isArabicMark(rune)) continue;
    out.write(_arabicLetters[char] ?? char);
  }
  return out.toString();
}

/// The key an Arabic name sorts by: [foldArabic] without a leading "ال",
/// so الأردن sorts under أ.
///
/// Only a bare "ال" is the article. It is dropped before folding, so
/// ألبانيا, whose أ folds to ا, keeps its letters and still sorts under أ.
String sortKeyArabic(String name) {
  final trimmed = name.trim();
  const article = 'ال';
  final withoutArticle =
      trimmed.startsWith(article) && trimmed.length > article.length
      ? trimmed.substring(article.length)
      : trimmed;
  return foldArabic(withoutArticle);
}
