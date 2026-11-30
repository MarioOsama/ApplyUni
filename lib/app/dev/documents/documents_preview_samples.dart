import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';

/// The hand-made documents the My documents screens show (spec 007, T066).
/// Every name is made up; no real file is ever read.
abstract final class DocumentsPreviewSamples {
  /// The passport's server id.
  static const int passportId = 1;

  /// The first attachment's server id; the next ones follow it.
  static const int attachmentId = 2;

  /// A passport photo, a PNG.
  static final StoredDocument passport = StoredDocument(
    id: passportId,
    type: DocumentType.passport,
    fileName: 'passport-sample.png',
    kind: FileKind.png,
    uploadedOn: DateTime(2026, 11, 24),
  );

  /// A certificate, a PDF.
  static final StoredDocument attachment = StoredDocument(
    id: attachmentId,
    type: DocumentType.attachment,
    fileName: 'certificate-sample.pdf',
    kind: FileKind.pdf,
    uploadedOn: DateTime(2026, 11, 20),
  );

  /// The id of [textAttachment].
  static const int textAttachmentId = 3;

  /// An attachment the server took although the app can't show it: a text
  /// file (D.18 without Try again).
  static final StoredDocument textAttachment = StoredDocument(
    id: textAttachmentId,
    type: DocumentType.attachment,
    fileName: 'notes-sample.txt',
    kind: FileKind.unknown,
    uploadedOn: DateTime(2026, 11, 20),
  );

  /// A passport whose name is 120 characters long.
  static final StoredDocument longNamePassport = StoredDocument(
    id: 4,
    type: DocumentType.passport,
    fileName: '${('passport-sample-' * 8).substring(0, 116)}.png',
    kind: FileKind.png,
    uploadedOn: DateTime(2026, 11, 24),
  );

  /// An attachment whose name is 120 characters long.
  static final StoredDocument longNameAttachment = StoredDocument(
    id: 5,
    type: DocumentType.attachment,
    fileName: '${('certificate-sample-' * 7).substring(0, 116)}.pdf',
    kind: FileKind.pdf,
    uploadedOn: DateTime(2026, 11, 20),
  );

  /// The name of the file an upload in progress is sending.
  static const String uploadingName = 'passport-upload-sample.png';

  /// The name of the file an attachment upload is sending.
  static const String attachmentUploadingName = 'transcript-sample.pdf';

  /// The name of the second attachment an upload is sending (two go up at
  /// once).
  static const String secondAttachmentUploadingName = 'photo-sample.jpg';

  /// The name of a refused file (D.6).
  static const String refusedName = 'notes-sample.txt';

  /// The names of the first attachments the previews list, in the order the
  /// server sends them (oldest first); later ones are numbered.
  static const List<(String, FileKind)> _attachmentNames = [
    ('certificate-sample.pdf', FileKind.pdf),
    ('diploma-sample.png', FileKind.png),
    ('reference-letter-sample.pdf', FileKind.pdf),
  ];

  /// [count] attachments with made-up names, oldest first, with the ids 2 to
  /// `count + 1`. The first one is [attachment]'s id, kind and date.
  static List<StoredDocument> attachments(int count) => [
    for (var i = 0; i < count; i++)
      StoredDocument(
        id: attachmentId + i,
        type: DocumentType.attachment,
        fileName: i < _attachmentNames.length
            ? _attachmentNames[i].$1
            : 'supporting-sample-${(i + 1).toString().padLeft(2, '0')}.pdf',
        kind: i < _attachmentNames.length
            ? _attachmentNames[i].$2
            : FileKind.pdf,
        uploadedOn: DateTime(2026, 11, 10).add(Duration(days: i)),
      ),
  ];

  /// The passport and the attachments: [attachment] is one of them, and
  /// [files] is any number of them (it wins over [attachment]). The status
  /// is complete with a passport and at least one attachment, as the
  /// server's is.
  static DocumentsStatus status({
    StoredDocument? passport,
    StoredDocument? attachment,
    List<StoredDocument>? files,
  }) {
    final attachments = files ?? [?attachment];
    return DocumentsStatus(
      complete: passport != null && attachments.isNotEmpty,
      passport: passport,
      attachments: attachments,
    );
  }
}
