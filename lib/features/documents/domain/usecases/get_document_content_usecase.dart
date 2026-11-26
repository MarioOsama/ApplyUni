import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Reads the file in a document slot for the preview (spec 007 US6).
///
/// The slot's [DocumentType] is the parameter. PROVISIONAL: the API has no
/// download yet (research R9). Every call asks the server: the bytes are
/// never kept.
class GetDocumentContentUseCase
    implements UseCase<DocumentContent, DocumentType> {
  /// Creates the use case.
  const GetDocumentContentUseCase(this._repository);

  final DocumentsRepository _repository;

  @override
  Future<Either<Failure, DocumentContent>> call(DocumentType params) =>
      _repository.fetchContent(params);
}
