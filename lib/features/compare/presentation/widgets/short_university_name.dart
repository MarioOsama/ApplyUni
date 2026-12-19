final RegExp _spaces = RegExp(r'\s+');
final RegExp _leading = RegExp(
  r'^(?:جامعة|university of)\s+',
  caseSensitive: false,
);
final RegExp _trailing = RegExp(r'\s+university$', caseSensitive: false);

/// A column header's short university name (spec 006, R10).
///
/// The catalogue has no short name, so this drops a leading "جامعة " or
/// "University of " and a trailing " University" ("Asia Pacific University"
/// → "Asia Pacific", "University of Malaya" → "Malaya", "جامعة APU" →
/// "APU"). Names without those words, or ones that would be left empty
/// ("University"), keep their full text. The view ellipsises the result
/// to one line.
String shortUniversityName(String name) {
  final full = name.trim().replaceAll(_spaces, ' ');
  final short = full.replaceFirst(_leading, '').replaceFirst(_trailing, '');
  return short.isEmpty ? full : short;
}
