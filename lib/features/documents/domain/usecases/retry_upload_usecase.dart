import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/upload_job_params.dart';
import 'package:fpdart/fpdart.dart';

/// Sends the failed job's file again (spec 007, FR-017..FR-019).
///
/// Always `Right`: asking for something the job's state doesn't allow does
/// nothing.
class RetryUploadUseCase implements UseCase<Unit, UploadJobParams> {
  /// Creates the use case.
  const RetryUploadUseCase(this._uploads);

  final DocumentUploads _uploads;

  @override
  Future<Either<Failure, Unit>> call(UploadJobParams params) async {
    await _uploads.retry(params.jobId);
    return const Right(unit);
  }
}
