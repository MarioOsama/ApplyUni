import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';

/// The uploads in flight, one job per [DocumentType] (spec 007, research R7,
/// data-model §2.3).
///
/// It lives apart from `DocumentsRepository` because sending a file needs
/// dio's `CancelToken`, which the domain can't import: the data-layer store
/// that implements this owns the tokens.
abstract interface class DocumentUploads {
  /// Every job by slot.
  ///
  /// A new listener gets the current map first, then each change.
  Stream<Map<DocumentType, UploadJob>> get jobs;

  /// Sends [file] into the [type] slot.
  ///
  /// With no connection, or a running job (uploading or done) already there
  /// for [type], nothing is sent and [file]'s temporary copy is discarded
  /// (see [UploadStartResult]). A failed job for [type] doesn't block: it is
  /// replaced by the new one and its file is discarded, unless it is [file]
  /// itself. Offline, the failed job stays, so Retry is still possible.
  Future<UploadStartResult> start(DocumentType type, PickedFile file);

  /// Sends the failed [type] job's file again; the same file, no new pick.
  ///
  /// Does nothing unless that job has failed.
  Future<void> retry(DocumentType type);

  /// Stops the [type] job and removes it, discarding its temporary file.
  Future<void> cancel(DocumentType type);

  /// Removes the failed [type] job, discarding its temporary file.
  ///
  /// Does nothing unless that job has failed.
  Future<void> dismiss(DocumentType type);
}
