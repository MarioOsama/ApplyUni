import 'package:apply_uni_app/app/dev/documents/documents_preview_entry.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kinds.dart';

/// The upload flow's sheets and messages (spec 007, T066): D.2, D.3, D.6,
/// D.7, D.8 and D.9. A picked file is a made-up one: what the stub picker
/// gives is the entry's `pick`, so "Choose a file" ends as the entry says.
const List<DocumentsPreviewEntry> documentsSheetEntries = [
  DocumentsPreviewEntry(
    'D.2 Choose a type',
    'Passport or Attachment; nothing is uploading',
    holds: DocumentsPreviewHolds.none,
    opening: DocumentsPreviewOpening.typeSheet,
  ),
  DocumentsPreviewEntry(
    'D.2 Choose a type, passport Uploading…',
    'The passport row is disabled and says Uploading…',
    holds: DocumentsPreviewHolds.attachment,
    jobs: DocumentsPreviewJobs.uploading,
    opening: DocumentsPreviewOpening.typeSheet,
  ),
  DocumentsPreviewEntry(
    'D.2 Choose a type, attachment limit',
    'Ten attachments are stored: the Attachment row is disabled and says why',
    holds: DocumentsPreviewHolds.ten,
    opening: DocumentsPreviewOpening.typeSheet,
  ),
  DocumentsPreviewEntry(
    'D.3 Choose a source, passport',
    'Take a photo, Choose from photos, Choose a file',
    holds: DocumentsPreviewHolds.none,
    opening: DocumentsPreviewOpening.sourcePassport,
  ),
  DocumentsPreviewEntry(
    'D.3 Choose a source, attachment',
    'The same sheet, titled for an attachment',
    holds: DocumentsPreviewHolds.none,
    opening: DocumentsPreviewOpening.sourceAttachment,
  ),
  DocumentsPreviewEntry(
    'D.6 File rejected, not supported',
    'A banner over the list; the next Upload tap clears it',
    pick: DocumentsPreviewPick.unsupported,
    opening: DocumentsPreviewOpening.rejected,
  ),
  DocumentsPreviewEntry(
    'D.6 File rejected, too big',
    'The banner names the file and its size',
    pick: DocumentsPreviewPick.tooBig,
    opening: DocumentsPreviewOpening.rejected,
  ),
  DocumentsPreviewEntry(
    'D.6 File rejected, could not be read',
    'The banner for a file the phone could not open',
    pick: DocumentsPreviewPick.unusable,
    opening: DocumentsPreviewOpening.rejected,
  ),
  DocumentsPreviewEntry(
    'D.7 Camera access is off',
    'Open Settings, Choose a file instead, Not now',
    pick: DocumentsPreviewPick.denied,
    opening: DocumentsPreviewOpening.deniedCamera,
  ),
  DocumentsPreviewEntry(
    'D.7 Photos access is off',
    'The photo library variant',
    pick: DocumentsPreviewPick.denied,
    opening: DocumentsPreviewOpening.deniedPhotos,
  ),
  DocumentsPreviewEntry(
    'D.8 Delete confirmation',
    'Tap the trash on a row; Delete takes the file away',
  ),
  DocumentsPreviewEntry(
    'D.8 Delete fails',
    'Tap the trash, then Delete: the row stays and a snackbar says why',
    delete: DocumentsPreviewDelete.failed,
  ),
  DocumentsPreviewEntry(
    'D.9 Replace your passport?',
    'Replace goes on to D.3; Keep the current one ends it',
    opening: DocumentsPreviewOpening.replacePassport,
  ),
];
