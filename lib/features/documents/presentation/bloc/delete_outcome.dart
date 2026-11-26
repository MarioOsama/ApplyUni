/// How a delete ended, for the page that asked (spec 007 US7).
///
/// A one-shot answer, like `retryUpload`'s bool: the page decides what to say
/// (data-model's transient `deleteFailed` is `failed` here).
enum DeleteOutcome {
  /// The server removed the file. The list follows through the repository's
  /// status stream, not from this answer.
  deleted,

  /// Nothing was sent: the list is not loaded, or this slot is already being
  /// deleted. The page says nothing; the second tap has no effect.
  ignored,

  /// The delete failed (any failure but a 401). The file stays; the page
  /// says so.
  failed,

  /// The phone has no connection, so nothing was sent.
  offline,

  /// The server refused the session (401). The session handler signs the
  /// student out and owns the message; the page says nothing.
  signedOut,
}
