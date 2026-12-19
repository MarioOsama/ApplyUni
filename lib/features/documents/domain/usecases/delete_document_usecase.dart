import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Removes one uploaded file (spec 007 US7).
///
/// The parameter is the file's server id. On success the repository's
/// `statusChanges` emits the status without the file, so nothing needs to
/// read the list again; a file that is already gone counts as removed; on any
/// other failure everything stays as it was.
class DeleteDocumentUseCase implements UseCase<Unit, int> {
  /// Creates the use case.
  const DeleteDocumentUseCase(this._repository);

  final DocumentsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(int params) =>
      _repository.deleteDocument(params);
}
