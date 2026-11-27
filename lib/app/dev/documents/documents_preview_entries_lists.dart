import 'package:apply_uni_app/app/dev/documents/documents_preview_entry.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kinds.dart';

/// The list and its states (spec 007, T066): D.1 with its variations, D.4,
/// D.5, D.10 – D.13 and Profile's row (D.14).
const List<DocumentsPreviewEntry> documentsListEntries = [
  DocumentsPreviewEntry(
    'D.1 My documents',
    'A passport and a certificate; tap a row for the preview',
  ),
  DocumentsPreviewEntry(
    'D.1 Long file names',
    'Names of 120 characters',
    holds: DocumentsPreviewHolds.longNames,
  ),
  DocumentsPreviewEntry(
    'D.1 Only a passport',
    'The Attachment group is left out',
    holds: DocumentsPreviewHolds.passport,
  ),
  DocumentsPreviewEntry(
    'D.1 Only an attachment',
    'The Passport group is left out',
    holds: DocumentsPreviewHolds.attachment,
  ),
  DocumentsPreviewEntry(
    'D.1 Phone offline, trash disabled',
    'The list stays; Upload and the trash buttons are disabled',
    opening: DocumentsPreviewOpening.goOffline,
  ),
  DocumentsPreviewEntry(
    'D.1 Deleting, trash disabled',
    "The passport's delete never ends; its trash is disabled",
    delete: DocumentsPreviewDelete.hangs,
    opening: DocumentsPreviewOpening.deleting,
  ),
  DocumentsPreviewEntry(
    'D.1 Replacement uploading, trash disabled',
    'The new passport uploads under the stored one',
    jobs: DocumentsPreviewJobs.replacing,
  ),
  DocumentsPreviewEntry(
    'D.4 Upload in progress',
    'The passport is uploading at 62 %; its X cancels',
    holds: DocumentsPreviewHolds.attachment,
    jobs: DocumentsPreviewJobs.uploading,
  ),
  DocumentsPreviewEntry(
    'D.4 Preparing the file',
    'No progress yet: the bar sweeps',
    holds: DocumentsPreviewHolds.passport,
    jobs: DocumentsPreviewJobs.preparing,
  ),
  DocumentsPreviewEntry(
    'D.5 Upload failed, no connection and timeout',
    'Retry and the X on each row; the X removes the row',
    holds: DocumentsPreviewHolds.none,
    jobs: DocumentsPreviewJobs.failedNetworkAndTimeout,
  ),
  DocumentsPreviewEntry(
    'D.5 Upload failed, too large and server error',
    'The other two reasons, with Retry and the X',
    holds: DocumentsPreviewHolds.none,
    jobs: DocumentsPreviewJobs.failedTooLargeAndServer,
  ),
  DocumentsPreviewEntry(
    'D.10 My documents empty',
    'Nothing uploaded; Upload a document',
    holds: DocumentsPreviewHolds.none,
  ),
  DocumentsPreviewEntry(
    'D.11 My documents loading',
    'The placeholders',
    read: DocumentsPreviewRead.loading,
  ),
  DocumentsPreviewEntry(
    'D.12 My documents error',
    'The server failed; Try again',
    read: DocumentsPreviewRead.failed,
  ),
  DocumentsPreviewEntry(
    'D.13 My documents offline',
    'No connection; Upload is disabled; Try again',
    offline: true,
  ),
  DocumentsPreviewEntry(
    'D.14 Profile row, both uploaded',
    'Passport · Attachment',
    screen: DocumentsPreviewScreen.profile,
  ),
  DocumentsPreviewEntry(
    'D.14 Profile row, nothing uploaded',
    'The row says what is missing',
    screen: DocumentsPreviewScreen.profile,
    holds: DocumentsPreviewHolds.none,
  ),
  DocumentsPreviewEntry(
    'D.14 Profile row, no passport',
    'The row says the passport is missing',
    screen: DocumentsPreviewScreen.profile,
    holds: DocumentsPreviewHolds.attachment,
  ),
  DocumentsPreviewEntry(
    'D.14 Profile row, no attachment',
    'The row says the attachment is missing',
    screen: DocumentsPreviewScreen.profile,
    holds: DocumentsPreviewHolds.passport,
  ),
];
