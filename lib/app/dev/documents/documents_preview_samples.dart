import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';

/// The hand-made documents the My documents screens show (spec 007, T066).
/// Every name is made up; no real file is ever read.
abstract final class DocumentsPreviewSamples {
  /// A passport photo, a PNG.
  static final StoredDocument passport = StoredDocument(
    type: DocumentType.passport,
    fileName: 'passport-sample.png',
    kind: FileKind.png,
    uploadedOn: DateTime(2026, 11, 24),
  );

  /// A certificate, a PDF.
  static final StoredDocument attachment = StoredDocument(
    type: DocumentType.attachment,
    fileName: 'certificate-sample.pdf',
    kind: FileKind.pdf,
    uploadedOn: DateTime(2026, 11, 20),
  );

  /// An attachment the server took although the app can't show it: a text
  /// file (D.18 without Try again).
  static final StoredDocument textAttachment = StoredDocument(
    type: DocumentType.attachment,
    fileName: 'notes-sample.txt',
    kind: FileKind.unknown,
    uploadedOn: DateTime(2026, 11, 20),
  );

  /// A passport whose name is 120 characters long.
  static final StoredDocument longNamePassport = StoredDocument(
    type: DocumentType.passport,
    fileName: '${('passport-sample-' * 8).substring(0, 116)}.png',
    kind: FileKind.png,
    uploadedOn: DateTime(2026, 11, 24),
  );

  /// An attachment whose name is 120 characters long.
  static final StoredDocument longNameAttachment = StoredDocument(
    type: DocumentType.attachment,
    fileName: '${('certificate-sample-' * 7).substring(0, 116)}.pdf',
    kind: FileKind.pdf,
    uploadedOn: DateTime(2026, 11, 20),
  );

  /// The name of the file an upload in progress is sending.
  static const String uploadingName = 'passport-upload-sample.png';

  /// The name of the file an attachment upload is sending.
  static const String attachmentUploadingName = 'transcript-sample.pdf';

  /// The name of a refused file (D.6).
  static const String refusedName = 'notes-sample.txt';

  /// Both documents, or one, or neither.
  static DocumentsStatus status({
    StoredDocument? passport,
    StoredDocument? attachment,
  }) => DocumentsStatus(
    complete: passport != null && attachment != null,
    passport: passport,
    attachment: attachment,
  );
}
