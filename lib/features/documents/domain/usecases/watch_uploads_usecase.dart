import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';

/// Watches the uploads in progress (spec 007, data-model §2.4).
///
/// Each value is every job the student has right now, oldest first: at most
/// one passport job and any number of attachment jobs. A finished or
/// dismissed job leaves the list. A new listener gets the current list first,
/// then every change (progress steps, failures, cancels).
class WatchUploadsUseCase implements StreamUseCase<List<UploadJob>, NoParams> {
  /// Creates the use case over the uploads contract.
  const WatchUploadsUseCase(this._uploads);

  final DocumentUploads _uploads;

  @override
  Stream<List<UploadJob>> call(NoParams params) => _uploads.jobs;
}
