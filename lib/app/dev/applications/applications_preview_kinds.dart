// What an Applications screens entry opens and how its stubs answer (spec
// 007, T066).

/// The 007 screens an entry opens.
enum ApplicationsPreviewScreen {
  /// The Applications tab (MA.1, MA.3 – MA.6).
  list,

  /// One application's page (MA.2, MA.7).
  details,
}

/// How the stub server answers the read an entry makes.
enum ApplicationsPreviewReply {
  /// With the sample applications.
  ok,

  /// With no application at all (MA.3).
  empty,

  /// Never: the screen stays on its placeholders (MA.4).
  loading,

  /// With a server error (MA.5).
  failed,

  /// With "no such application" for the id (MA.7).
  notFound,
}

/// What an entry does by itself once its screen is up, as the student or
/// the phone would.
enum ApplicationsPreviewOpening {
  /// Nothing.
  none,

  /// A pull to refresh that the server then fails (MA.1's snackbar).
  refreshFails,

  /// The phone loses its connection (the offline bar over the cards).
  goOffline,
}
