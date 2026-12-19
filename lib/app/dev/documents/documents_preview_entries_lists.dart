import 'package:apply_uni_app/app/dev/documents/documents_preview_entry.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kinds.dart';

/// The list and its states (spec 007, T066): D.1 with its variations, D.4,
/// D.5, D.10 – D.13 and Profile's row (D.14).
const List<DocumentsPreviewEntry> documentsListEntries = [
  DocumentsPreviewEntry(
    'D.1 My documents',
    'A passport (1 of 1) and one attachment (1 file); tap a row for the '
        'preview',
  ),
  DocumentsPreviewEntry(
    'D.1 Three attachments',
    'Passport 1 of 1 and Attachments 3 files, each row with its trash',
    holds: DocumentsPreviewHolds.several,
  ),
  DocumentsPreviewEntry(
    'D.1 Ten attachments',
    'The most the server allows: 10 files; Upload opens D.2 with the limit',
    holds: DocumentsPreviewHolds.ten,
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
    'One file; the Passport group is left out',
    holds: DocumentsPreviewHolds.attachment,
  ),
  DocumentsPreviewEntry(
    'D.1 Only attachments',
    'Three files; the Passport group is left out',
    holds: DocumentsPreviewHolds.attachments,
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
    'D.4 Attachments uploading next to listed files',
    'Two attachments go up at once under the three stored ones',
    holds: DocumentsPreviewHolds.several,
    jobs: DocumentsPreviewJobs.attachmentsRunning,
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
    'D.5 Upload failed, attachment limit',
    'The reason and the X only: no Try again until a file is deleted',
    holds: DocumentsPreviewHolds.ten,
    jobs: DocumentsPreviewJobs.failedAttachmentLimit,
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
    'D.14 Profile row, one attachment',
    'Passport · 1 attachment',
    screen: DocumentsPreviewScreen.profile,
  ),
  DocumentsPreviewEntry(
    'D.14 Profile row, three attachments',
    'Passport · 3 attachments',
    screen: DocumentsPreviewScreen.profile,
    holds: DocumentsPreviewHolds.several,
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
    'The row says there are no attachments',
    screen: DocumentsPreviewScreen.profile,
    holds: DocumentsPreviewHolds.passport,
  ),
];
