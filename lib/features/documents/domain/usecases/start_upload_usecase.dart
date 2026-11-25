import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [StartUploadUseCase] is asked.
class StartUploadParams extends Equatable {
  /// Creates the params: send [file] into the [type] slot.
  const StartUploadParams(this.type, this.file);

  /// The slot to fill.
  final DocumentType type;

  /// The prepared file.
  final PickedFile file;

  @override
  List<Object?> get props => [type, file];
}

/// Starts an upload (spec 007, FR-017).
///
/// Always `Right`: the outcomes (offline, busy) are [UploadStartResult]s,
/// and a failed send shows up on the job, not here.
class StartUploadUseCase
    implements UseCase<UploadStartResult, StartUploadParams> {
  /// Creates the use case.
  const StartUploadUseCase(this._uploads);

  final DocumentUploads _uploads;

  @override
  Future<Either<Failure, UploadStartResult>> call(
    StartUploadParams params,
  ) async => Right(await _uploads.start(params.type, params.file));
}
