/// Bar widths of the skeleton card, as fractions of the available width
/// (data-model §5, C:SkeletonCard).
///
/// They are unitless, so they don't scale. Varying the widths row by row
/// makes the placeholder read as text rather than as a grid of blocks.
abstract final class AppSkeletonFractions {
  /// The header's title bar.
  static const double headerTitle = 0.60;

  /// The header's secondary bar.
  static const double headerSubtitle = 0.30;

  /// The text column of a row, beside its trailing block.
  static const double rowColumn = 0.65;

  /// A row's first bar, by row index.
  static const List<double> rowLineA = [0.80, 0.70, 0.75, 0.65];

  /// A row's second bar, by row index.
  static const List<double> rowLineB = [0.55, 0.40, 0.50, 0.45];

  /// MA.4's card title bar (spec 007): the title's share of the card's
  /// content width.
  static const double applicationTitle = 0.70;

  /// MA.4's card field and level bar.
  static const double applicationSubtitle = 0.45;

  /// MA.4's "Sent" bar at the end of the bottom row.
  static const double applicationSent = 0.36;

  /// D.11's first group label bar (spec 007): its share of the content
  /// width.
  static const double documentLabelShort = 0.25;

  /// D.11's second group label bar.
  static const double documentLabelLong = 0.30;

  /// D.11's file name bar: its share of the row's text column.
  static const double documentName = 0.65;

  /// D.11's file meta bar, under the name.
  static const double documentMeta = 0.40;

  /// N.10's row title bar (spec 008): its share of the row's text column.
  static const double notificationTitle = 0.55;

  /// N.10's first text bar, under the title.
  static const double notificationLineLong = 0.90;

  /// N.10's second text bar.
  static const double notificationLineShort = 0.70;
}
