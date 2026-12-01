import 'package:apply_uni_app/app/dev/apply/apply_preview_kinds.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:fpdart/fpdart.dart';

/// An in-memory [DocumentsRepository] for Review's documents check (spec
/// 007 US10): the status is what [documents] says. Only the status is read
/// on Review; nothing leaves the phone.
final class ApplyPreviewDocumentsRepository implements DocumentsRepository {
  /// Creates the stub.
  const ApplyPreviewDocumentsRepository(this.documents);

  /// What the check answers.
  final ApplyPreviewDocuments documents;

  static const StoredDocument _passport = StoredDocument(
    id: 1,
    type: DocumentType.passport,
    fileName: 'passport.pdf',
    kind: FileKind.pdf,
  );

  static const StoredDocument _attachment = StoredDocument(
    id: 2,
    type: DocumentType.attachment,
    fileName: 'certificate.pdf',
    kind: FileKind.pdf,
  );

  @override
  Future<Either<Failure, DocumentsStatus>> getStatus({
    bool refresh = false,
  }) async => Right(switch (documents) {
    ApplyPreviewDocuments.complete => const DocumentsStatus(
      complete: true,
      passport: _passport,
      attachments: [_attachment],
    ),
    ApplyPreviewDocuments.bothMissing => const DocumentsStatus(
      complete: false,
    ),
    ApplyPreviewDocuments.passportMissing => const DocumentsStatus(
      complete: false,
      attachments: [_attachment],
    ),
    ApplyPreviewDocuments.attachmentMissing => const DocumentsStatus(
      complete: false,
      passport: _passport,
    ),
  });

  @override
  Future<Either<Failure, DocumentContent>> fetchContent(int id) =>
      Future.value(const Left(Failure.unknown()));

  @override
  Future<Either<Failure, Unit>> deleteDocument(int id) =>
      Future.value(const Left(Failure.unknown()));

  @override
  Stream<DocumentsStatus> get statusChanges => const Stream.empty();
}
