import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Reads one uploaded file for the preview (spec 007 US6).
///
/// The parameter is the file's server id. Every call asks the server: the
/// bytes are never kept.
class GetDocumentContentUseCase implements UseCase<DocumentContent, int> {
  /// Creates the use case.
  const GetDocumentContentUseCase(this._repository);

  final DocumentsRepository _repository;

  @override
  Future<Either<Failure, DocumentContent>> call(int params) =>
      _repository.fetchContent(params);
}
