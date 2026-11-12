/// What saving a programme came to, when the server answered (spec 006,
/// data-model §3.2).
enum SaveOutcome {
  /// It is in the student's Saved list (also when it already was).
  saved,

  /// The server no longer has the programme (400 "Program not found."): it
  /// left the catalogue. Nothing was saved.
  programmeGone,
}

/// What removing a saved programme came to.
enum RemoveOutcome {
  /// It is no longer in the list: removed now, or already gone (400
  /// "Program is not in the wishlist.").
  removed,
}
