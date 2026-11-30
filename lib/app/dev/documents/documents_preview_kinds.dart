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
  /// Both documents: a PNG passport and one PDF certificate.
  both,

  /// A passport and three attachments (D.1's counter reads "3 files").
  several,

  /// A passport and ten attachments, the most the server allows (D.2's
  /// Attachment option is disabled).
  ten,

  /// Three attachments and no passport.
  attachments,

  /// Only the passport.
  passport,

  /// Only one attachment.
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

  /// Two attachments are uploading at once, next to the listed files (D.4:
  /// several uploads of a type run together).
  attachmentsRunning,

  /// An attachment was refused because the student already keeps the most
  /// the server allows (D.5's limit reason: the X only, no Try again).
  failedAttachmentLimit,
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
/// (`DocumentsRoutes` passes `DocumentPreviewOptions` the same way). There
/// is no cold-link case: the preview finds its file by id whichever way it
/// is opened (research R13).
enum DocumentsPreviewSlot {
  /// From the list, nothing uploading: an enabled trash, and Replace for the
  /// passport.
  idle,

  /// From the list while the passport's replacement uploads: no Replace, and
  /// a disabled trash.
  busy,
}
