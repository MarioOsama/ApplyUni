/// Where a catalogue screen's load stands (spec 005, data-model §5).
///
/// Each screen uses the values its frames draw: only U.11, U.3 and P.3
/// have an empty state, and only U.7, P.1 and P.6 a not-found one. The
/// failure itself travels next to the status, in the screen's state.
enum CatalogueStatus {
  /// Loading with nothing to show yet: the placeholders (U.8).
  loading,

  /// Loaded.
  success,

  /// Loaded, and there is nothing in it.
  empty,

  /// The load failed with something other than a lost connection.
  failure,

  /// The phone is offline, or the request never reached the server.
  offline,

  /// The university or programme isn't in the catalogue.
  notFound,
}
