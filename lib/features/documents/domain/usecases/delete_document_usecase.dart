import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Removes the file in a document slot (spec 007 US7).
///
/// The slot's [DocumentType] is the parameter. On success the repository's
/// `statusChanges` emits the status without the file, so nothing needs to
/// read the list again; on a failure everything stays as it was.
class DeleteDocumentUseCase implements UseCase<Unit, DocumentType> {
  /// Creates the use case.
  const DeleteDocumentUseCase(this._repository);

  final DocumentsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(DocumentType params) =>
      _repository.deleteDocument(params);
}
