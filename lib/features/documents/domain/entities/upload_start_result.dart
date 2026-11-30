/// What asking to start an upload gave (spec 007, data-model §2.3).
enum UploadStartResult {
  /// A job was made and the upload is under way.
  started,

  /// There is no connection: no job was made and nothing was sent.
  offline,

  /// The passport already has a running job (uploading or done): the
  /// request was ignored and no second send was made. A failed passport job
  /// is not running: a new start replaces it. An attachment is never busy.
  busy,

  /// An attachment would pass the most the student may keep, counting the
  /// listed ones and the jobs not yet finished: no job was made and nothing
  /// was sent.
  limitReached,
}
