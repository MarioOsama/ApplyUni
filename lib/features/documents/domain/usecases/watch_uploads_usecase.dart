import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';

/// Watches the uploads in progress, by slot (spec 007, data-model §2.4).
///
/// Each value is every job the student has right now, at most one per
/// [DocumentType]; a finished or dismissed job leaves the map. A new
/// listener gets the current map first, then every change (progress steps,
/// failures, cancels).
class WatchUploadsUseCase
    implements StreamUseCase<Map<DocumentType, UploadJob>, NoParams> {
  /// Creates the use case over the uploads contract.
  const WatchUploadsUseCase(this._uploads);

  final DocumentUploads _uploads;

  @override
  Stream<Map<DocumentType, UploadJob>> call(NoParams params) => _uploads.jobs;
}
