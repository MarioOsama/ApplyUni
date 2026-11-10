import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:flutter/widgets.dart';

/// A field tile's glyph, from keywords in the field's key (spec 005,
/// research R5). The first row that matches wins, so the order settles the
/// names that hold two keywords; anything else gets book-open.
///
/// A keyword matches only at the start of a word, so "art" doesn't match
/// "earth" and "technolog" doesn't match "biotechnology".
IconData fieldIcon(String key) {
  for (final (pattern, icon) in _rows) {
    if (pattern.hasMatch(key)) return icon;
  }
  return AppIcons.bookOpen;
}

RegExp _words(String stems) => RegExp('(?:^|[^a-z])(?:$stems)');

// The order matters: "artificial intelligence" and "information &
// communication technology" must reach the CPU before palette and
// megaphone; "culinary management" the plane before the briefcase;
// "interior design" the building before the palette; "education,
// psychology" the cap before the brain. "Non-Engineering" isn't
// engineering: it takes the default.
final List<(RegExp, IconData)> _rows = [
  (RegExp('^non-'), AppIcons.bookOpen),
  (_words('account|bank|financ'), AppIcons.landmark),
  (_words('architect|interior|built'), AppIcons.building2),
  (_words('comput|information|technolog|intelligence'), AppIcons.cpu),
  (_words('tourism|culinary'), AppIcons.plane),
  (
    _words('business|buiss|manag|market|logistic|human resource'),
    AppIcons.briefcase,
  ),
  (_words('engineer'), AppIcons.cog),
  (
    _words('medic|health|nurs|pharm|dent|physio|biomed'),
    AppIcons.stethoscope,
  ),
  (_words('law|relation'), AppIcons.scale),
  (_words('educat|teach|childhood|learning'), AppIcons.graduationCap),
  (_words('science|bio|micro|agri'), AppIcons.flaskConical),
  (_words('media|communication'), AppIcons.megaphone),
  (_words('psych|philosoph'), AppIcons.brain),
  (_words('sport'), AppIcons.trophy),
  (_words('econom'), AppIcons.chartLine),
  (_words('art|design|multimedia|fashion|cinema'), AppIcons.palette),
];
