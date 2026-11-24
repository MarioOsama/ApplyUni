/// Something the Compare page tells the student once, as a snackbar (spec
/// 006, FR-034).
///
/// Effects ride in `CompareState.effect` and are compared by identity, so
/// the page shows each one once. Create a new instance every time: never a
/// `const` one.
sealed class CompareEffect {
  /// Creates an effect.
  CompareEffect();
}

/// The catalogue no longer has a compared programme, so the refresh took
/// it out of the comparison: "{name} is no longer in the catalogue, so it
/// was removed."
final class CompareLeftCatalogue extends CompareEffect {
  /// Creates the effect for the programme called [name].
  CompareLeftCatalogue(this.name);

  /// The programme's name as the catalogue last sent it.
  final String name;
}
