/// What adding a programme to the comparison did (spec 006, US8).
enum AddToComparisonResult {
  /// It is in now, last.
  added,

  /// Three are already in: nothing changed (C.5).
  full,

  /// It was in already: nothing changed.
  alreadyIn,
}
