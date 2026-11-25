import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [GetDocumentsStatusUseCase] is asked.
class GetDocumentsStatusParams extends Equatable {
  /// Creates the params; [refresh] asks the server again.
  const GetDocumentsStatusParams({this.refresh = false});

  /// Whether to ask the server even when the status is in memory (pull to
  /// refresh, and Review's recheck after My documents closes).
  final bool refresh;

  @override
  List<Object?> get props => [refresh];
}

/// Reads the student's documents status (spec 007, research R14).
///
/// My documents, the Profile row and apply's Review all use it.
class GetDocumentsStatusUseCase
    implements UseCase<DocumentsStatus, GetDocumentsStatusParams> {
  /// Creates the use case.
  const GetDocumentsStatusUseCase(this._repository);

  final DocumentsRepository _repository;

  @override
  Future<Either<Failure, DocumentsStatus>> call(
    GetDocumentsStatusParams params,
  ) => _repository.getStatus(refresh: params.refresh);
}
