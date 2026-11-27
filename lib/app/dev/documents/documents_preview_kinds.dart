// What a My documents screens entry opens and how its stubs answer (spec
// 007, T066).

/// The 007 screens an entry opens.
enum DocumentsPreviewScreen {
  /// My documents (D.1, D.10 – D.13), with the upload flow's sheets.
  list,

  /// A document's preview (D.15 – D.19).
  preview,

  /// Profile's "My documents" row (D.14).
  profile,
}

/// What the stub's `Documents/mine` holds.
enum DocumentsPreviewHolds {
  /// Both documents: a PNG passport and a PDF certificate.
  both,

  /// Only the passport.
  passport,

  /// Only the attachment.
  attachment,

  /// Neither (D.10).
  none,

  /// Both, with names of 120 characters.
  longNames,

  /// A passport and a text file as the attachment (D.18 without Try again).
  textAttachment,
}

/// How the stub answers the read of `Documents/mine`.
enum DocumentsPreviewRead {
  /// With what [DocumentsPreviewHolds] says.
  ok,

  /// Never: the screen stays on its placeholders (D.11).
  loading,

  /// With a server error (D.12).
  failed,
}

/// The uploads the stub store starts with.
enum DocumentsPreviewJobs {
  /// None.
  none,

  /// The passport is uploading at 62 % (D.4).
  uploading,

  /// The attachment is being prepared: no progress yet (D.4's sweeping bar).
  preparing,

  /// A replacement of the stored passport is uploading, under its row
  /// (D.1's trash is disabled).
  replacing,

  /// The passport failed for want of a connection and the attachment timed
  /// out (D.5, each with Retry and its X).
  failedNetworkAndTimeout,

  /// The passport was too large for the server and the attachment hit a
  /// server error (D.5).
  failedTooLargeAndServer,
}

/// How the stub answers the fetch of a document's bytes (the preview).
enum DocumentsPreviewContent {
  /// With the sample PNG (D.15).
  image,

  /// With the sample two-page PDF (D.16).
  pdf,

  /// With a file of a kind the app can't show (D.18, no Try again).
  unshowable,

  /// With a server error (D.18, with Try again).
  failed,

  /// Never: the preview stays on D.17.
  loading,
}

/// How the stub answers a delete.
enum DocumentsPreviewDelete {
  /// The file leaves its slot.
  ok,

  /// With a server error: the row stays and a snackbar says why.
  failed,

  /// Never: the trash stays disabled.
  hangs,
}

/// What the stub picker gives when the student picks a file.
enum DocumentsPreviewPick {
  /// A usable file: it starts uploading.
  file,

  /// A file that is not a PDF, JPG or PNG (D.6).
  unsupported,

  /// A file over 15 MB (D.6).
  tooBig,

  /// A file that could not be read (D.6).
  unusable,

  /// Camera and photos access are off (D.7).
  denied,
}

/// What an entry does by itself once its screen is up, as the student or the
/// phone would.
enum DocumentsPreviewOpening {
  /// Nothing.
  none,

  /// "Upload a document" is tapped: D.2.
  typeSheet,

  /// D.3 opens for the passport.
  sourcePassport,

  /// D.3 opens for the attachment.
  sourceAttachment,

  /// D.9 opens for the passport.
  replacePassport,

  /// D.9 opens for the attachment.
  replaceAttachment,

  /// D.6's banner shows for the refusal the entry's pick holds.
  rejected,

  /// D.7 opens for the camera.
  deniedCamera,

  /// D.7 opens for the photo library.
  deniedPhotos,

  /// The phone loses its connection.
  goOffline,

  /// The passport's delete runs and never ends: its trash is disabled.
  deleting,
}

/// How a preview was opened, which decides its Replace and trash buttons
/// (`DocumentsRoutes` passes `DocumentPreviewOptions` the same way).
enum DocumentsPreviewSlot {
  /// By a link with no list under it: no Replace and no trash.
  cold,

  /// From the list, the slot idle: Replace and an enabled trash.
  idle,

  /// From the list while the slot's replacement uploads: no Replace, and a
  /// disabled trash.
  busy,
}
