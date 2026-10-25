/// Motion tokens (spec 002 data-model §5).
///
/// The design is static, so both durations are derived (research R13, R14)
/// and shown as "derived" in the gallery for review.
abstract final class AppMotion {
  /// One sweep of the skeleton shimmer: 1500 ms. Slow enough to read as
  /// "loading" rather than flicker (FR-027).
  static const Duration shimmerPeriod = Duration(milliseconds: 1500);

  /// The cross-fade between a control's states (pressed, disabled,
  /// loading): 150 ms. Short enough that taps still feel immediate.
  static const Duration stateChange = Duration(milliseconds: 150);
}
