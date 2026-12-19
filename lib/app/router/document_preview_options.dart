import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:flutter/foundation.dart';

/// What the list that pushed a file's preview tells it, passed as the
/// route's `extra` (spec 007 US6, US7; research R13).
///
/// The list knows two things the preview can't read for itself: the file it
/// was tapped on, which saves the lookup, and whether a passport replacement
/// is uploading, which makes the passport's trash and Replace unavailable.
/// A preview opened from a link has no options: it finds the file by its id
/// and, knowing of no upload, treats the passport as idle. The route also
/// accepts a bare [StoredDocument] as `extra`, meaning the same with no
/// replacement running.
///
/// An attachment's preview never depends on uploads: they add files and
/// touch none that is stored.
@immutable
class DocumentPreviewOptions {
  /// Creates the options.
  const DocumentPreviewOptions({
    this.document,
    this.passportReplacing = false,
  });

  /// The file as the list knows it, or null when it is not known.
  final StoredDocument? document;

  /// Whether a passport replacement is uploading. While it is, the passport's
  /// preview has no Replace (the store would refuse a second file with no
  /// word to the student) and its trash is drawn disabled.
  final bool passportReplacing;

  @override
  bool operator ==(Object other) =>
      other is DocumentPreviewOptions &&
      other.document == document &&
      other.passportReplacing == passportReplacing;

  @override
  int get hashCode => Object.hash(document, passportReplacing);

  // The document's name is the student's personal data (FR-030).
  @override
  String toString() =>
      'DocumentPreviewOptions(passportReplacing: '
      '$passportReplacing)';
}
