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
}
