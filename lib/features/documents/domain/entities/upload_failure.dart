/// Why an upload failed (spec 007, data-model §2.1); each maps to one
/// localized line.
enum UploadFailure {
  /// No connection.
  network,

  /// The server took too long.
  timeout,

  /// The server refused the file as too large.
  tooLarge,

  /// Any other server answer, or an unexpected error.
  server,

  /// The session ended; the job is dropped.
  sessionExpired,
}
