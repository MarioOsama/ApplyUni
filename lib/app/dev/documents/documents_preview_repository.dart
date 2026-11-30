import 'dart:async';

import 'package:apply_uni_app/app/dev/documents/documents_preview_bytes.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kinds.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:fpdart/fpdart.dart';

/// An in-memory [DocumentsRepository] for the My documents screens (spec
/// 007, T066): the status starts as `initial` and answers as [read] says,
/// the bytes are generated in code as [content] says, and a delete answers
/// as [delete] says. A delete that succeeds takes the file out of the status
/// and tells [statusChanges], as the real repository does. Nothing leaves
/// the phone.
///
/// The bytes and the delete come from here, never the network.
final class DocumentsPreviewRepository implements DocumentsRepository {
  /// Creates the stub.
  DocumentsPreviewRepository({
    required DocumentsStatus initial,
    this.read = DocumentsPreviewRead.ok,
    this.content = DocumentsPreviewContent.image,
    this.delete = DocumentsPreviewDelete.ok,
  }) : _status = initial;

  /// How the read of the status answers.
  final DocumentsPreviewRead read;

  /// How the fetch of a file's bytes answers.
  final DocumentsPreviewContent content;

  /// How a delete answers.
  final DocumentsPreviewDelete delete;

  DocumentsStatus _status;
  final StreamController<DocumentsStatus> _changes =
      StreamController<DocumentsStatus>.broadcast();

  // An answer that never comes, for the placeholders.
  final Completer<Never> _never = Completer<Never>();

  /// Ends the status stream; call it when the entry is left.
  Future<void> close() => _changes.close();

  @override
  Future<Either<Failure, DocumentsStatus>> getStatus({
    bool refresh = false,
  }) => switch (read) {
    DocumentsPreviewRead.loading => _never.future,
    DocumentsPreviewRead.failed => Future.value(
      const Left(Failure.server(statusCode: 500)),
    ),
    DocumentsPreviewRead.ok => Future.value(Right(_status)),
  };

  @override
  Future<Either<Failure, DocumentContent>> fetchContent(int id) =>
      switch (content) {
        DocumentsPreviewContent.loading => _never.future,
        DocumentsPreviewContent.failed => Future.value(
          const Left(Failure.server(statusCode: 500)),
        ),
        DocumentsPreviewContent.image => Future.value(
          Right(
            DocumentContent(
              kind: FileKind.png,
              bytes: DocumentsPreviewBytes.png(),
            ),
          ),
        ),
        DocumentsPreviewContent.pdf => Future.value(
          Right(
            DocumentContent(
              kind: FileKind.pdf,
              bytes: DocumentsPreviewBytes.pdf(),
            ),
          ),
        ),
        DocumentsPreviewContent.unshowable => Future.value(
          Right(
            DocumentContent(
              kind: FileKind.unknown,
              bytes: DocumentsPreviewBytes.pdf(),
            ),
          ),
        ),
      };

  @override
  Future<Either<Failure, Unit>> deleteDocument(int id) async {
    switch (delete) {
      case DocumentsPreviewDelete.hangs:
        return _never.future;
      case DocumentsPreviewDelete.failed:
        return const Left(Failure.server(statusCode: 500));
      case DocumentsPreviewDelete.ok:
        final passport = _status.passport?.id == id ? null : _status.passport;
        final attachments = [
          for (final attachment in _status.attachments)
            if (attachment.id != id) attachment,
        ];
        // Complete as the server says it: a passport and an attachment.
        _status = DocumentsStatus(
          complete: passport != null && attachments.isNotEmpty,
          passport: passport,
          attachments: attachments,
          maxAttachments: _status.maxAttachments,
        );
        if (!_changes.isClosed) _changes.add(_status);
        return const Right(unit);
    }
  }

  @override
  Stream<DocumentsStatus> get statusChanges => _changes.stream;
}
