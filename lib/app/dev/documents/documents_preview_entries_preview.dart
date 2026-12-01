import 'package:apply_uni_app/app/dev/documents/documents_preview_entry.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_samples.dart';

/// A document's preview (spec 007, T066): D.15 – D.19 and the buttons'
/// states. The bytes come from the stub, never the network.
const List<DocumentsPreviewEntry> documentsPreviewEntries = [
  DocumentsPreviewEntry(
    'D.15 Preview, image',
    'Pinch to zoom; Replace; the trash opens D.8',
    screen: DocumentsPreviewScreen.preview,
  ),
  DocumentsPreviewEntry(
    'D.15 Preview, trash disabled while deleting',
    'The delete never ends: the trash and Replace are disabled',
    screen: DocumentsPreviewScreen.preview,
    delete: DocumentsPreviewDelete.hangs,
    opening: DocumentsPreviewOpening.deleting,
  ),
  DocumentsPreviewEntry(
    'D.15 Preview, replacement uploading',
    'No Replace; the trash is drawn disabled',
    screen: DocumentsPreviewScreen.preview,
    slot: DocumentsPreviewSlot.busy,
  ),
  DocumentsPreviewEntry(
    'D.15 Preview, an attachment among several',
    'The second of three files, found by its id: the trash, no Replace',
    screen: DocumentsPreviewScreen.preview,
    holds: DocumentsPreviewHolds.several,
    fileId: DocumentsPreviewSamples.attachmentId + 1,
  ),
  DocumentsPreviewEntry(
    'D.16 Preview, PDF',
    'Two pages with the 1 / 2 pill; an attachment, so no Replace',
    screen: DocumentsPreviewScreen.preview,
    content: DocumentsPreviewContent.pdf,
    fileId: DocumentsPreviewSamples.attachmentId,
  ),
  DocumentsPreviewEntry(
    'D.17 Preview, opening',
    'The file is being fetched',
    screen: DocumentsPreviewScreen.preview,
    content: DocumentsPreviewContent.loading,
  ),
  DocumentsPreviewEntry(
    'D.18 Preview, cannot open',
    'The fetch failed; Try again',
    screen: DocumentsPreviewScreen.preview,
    content: DocumentsPreviewContent.failed,
  ),
  DocumentsPreviewEntry(
    'D.18 Preview, a file the app cannot show',
    'A text file: the message without Try again',
    screen: DocumentsPreviewScreen.preview,
    holds: DocumentsPreviewHolds.textAttachment,
    content: DocumentsPreviewContent.unshowable,
    fileId: DocumentsPreviewSamples.textAttachmentId,
  ),
  DocumentsPreviewEntry(
    'D.19 Preview, offline',
    'No connection; Try again',
    screen: DocumentsPreviewScreen.preview,
    offline: true,
  ),
];
