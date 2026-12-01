final RegExp _leadingDay = RegExp(r'^\s*(\d{4})-(\d{2})-(\d{2})(?!\d)');

/// The calendar day written at the start of [iso], as a local midnight
/// `DateTime(year, month, day)`; null when [iso] is null or doesn't start
/// with a real `yyyy-MM-dd` date.
///
/// The server writes its dates in its own time zone (`…T13:09:08+02:00`, or
/// with no offset at all), and the student must see the day as written, so
/// the time and the offset are ignored and nothing is converted. Parsing the
/// whole text with `DateTime.parse` would convert it to UTC and could shift
/// the day (spec 007, research R4).
DateTime? writtenDay(String? iso) {
  if (iso == null) return null;
  final match = _leadingDay.firstMatch(iso);
  if (match == null) return null;
  // The three groups are not optional in the pattern, so a match has them.
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime(year, month, day);
  // DateTime rolls an impossible date over (31 February becomes 3 March);
  // a day that changed means the text was not a date.
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}
