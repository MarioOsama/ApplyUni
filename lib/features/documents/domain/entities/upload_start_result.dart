/// What asking to start an upload gave (spec 007, data-model §2.3).
enum UploadStartResult {
  /// A job was made and the upload is under way.
  started,

  /// There is no connection: no job was made and nothing was sent.
  offline,

  /// That type already has a running job (uploading or done): the request
  /// was ignored and no second send was made. A failed job is not running:
  /// a new start replaces it.
  busy,
}
