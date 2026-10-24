/// The build flavor the app was started with.
///
/// Each flavor has its own entry point (`main_dev.dart`, `main_prod.dart`)
/// and its own `env/<flavor>.json` define file.
enum Flavor {
  /// Development build: crash reporting off, debug tools visible.
  dev,

  /// Production build shipped to the stores.
  prod;

  /// Returns the flavor whose name is exactly [value], or `null` when no
  /// flavor matches.
  ///
  /// The match is exact (no trimming or case folding) so that a typo in an
  /// env file fails fast instead of silently picking a flavor.
  static Flavor? tryParse(String value) {
    for (final flavor in Flavor.values) {
      if (flavor.name == value) return flavor;
    }
    return null;
  }
}
