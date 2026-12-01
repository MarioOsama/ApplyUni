import 'package:apply_uni_app/app/dev/documents/documents_preview_entries_lists.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_entries_preview.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_entries_sheets.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_samples.dart';

/// One My documents screens entry (spec 007, T066): the real screen, in the
/// state Maro reviews, over stubs. Labels are English: the page is never
/// user-facing (research R15 of spec 002).
final class DocumentsPreviewEntry {
  /// Creates an entry; the defaults are My documents with both documents, a
  /// working connection and nothing uploading.
  const DocumentsPreviewEntry(
    this.title,
    this.subtitle, {
    this.screen = DocumentsPreviewScreen.list,
    this.holds = DocumentsPreviewHolds.both,
    this.read = DocumentsPreviewRead.ok,
    this.offline = false,
    this.jobs = DocumentsPreviewJobs.none,
    this.content = DocumentsPreviewContent.image,
    this.delete = DocumentsPreviewDelete.ok,
    this.pick = DocumentsPreviewPick.file,
    this.opening = DocumentsPreviewOpening.none,
    this.fileId = DocumentsPreviewSamples.passportId,
    this.slot = DocumentsPreviewSlot.idle,
  });

  /// The frame and state, such as "D.12 My documents error".
  final String title;

  /// What shows, in a few words.
  final String subtitle;

  /// The screen it opens.
  final DocumentsPreviewScreen screen;

  /// What the student has uploaded.
  final DocumentsPreviewHolds holds;

  /// How the read of the documents answers.
  final DocumentsPreviewRead read;

  /// Whether the phone starts offline.
  final bool offline;

  /// The uploads under way when the entry opens.
  final DocumentsPreviewJobs jobs;

  /// How the fetch of a file's bytes answers (the preview).
  final DocumentsPreviewContent content;

  /// How a delete answers.
  final DocumentsPreviewDelete delete;

  /// What a pick gives.
  final DocumentsPreviewPick pick;

  /// What the entry does by itself once its screen is up.
  final DocumentsPreviewOpening opening;

  /// The server id of the file a preview shows (the passport's by default).
  final int fileId;

  /// How a preview was opened.
  final DocumentsPreviewSlot slot;

  /// Whether the entry keeps animating (placeholders, a sweeping bar), so it
  /// never settles.
  bool get animates =>
      read == DocumentsPreviewRead.loading ||
      jobs == DocumentsPreviewJobs.preparing ||
      (screen == DocumentsPreviewScreen.preview &&
          content == DocumentsPreviewContent.loading);

  /// Every entry, in review order: D.1 – D.19.
  static const List<DocumentsPreviewEntry> all = [
    ...documentsListEntries,
    ...documentsSheetEntries,
    ...documentsPreviewEntries,
  ];
}
