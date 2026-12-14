/// What a contact send came to when the server answered (spec 009 R11).
///
/// Everything else (no connection, a timeout, a server error) is a
/// `Failure`, and the text is kept.
enum ContactOutcome {
  /// The server took the message: CT.5.
  sent,

  /// The server refused a message sent with no session (a guest): CT.9. The
  /// text is kept, and a guest has no session to expire.
  needsAccount,
}
