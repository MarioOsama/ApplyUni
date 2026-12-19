import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';

/// The uploads in flight, one job per file (spec 007, research R7 and R7a,
/// data-model §2.3): at most one passport job, any number of attachment
/// jobs.
///
/// It lives apart from `DocumentsRepository` because sending a file needs
/// dio's `CancelToken`, which the domain can't import: the data-layer store
/// that implements this owns the tokens.
abstract interface class DocumentUploads {
  /// Every job, oldest first (a retry keeps its place).
  ///
  /// A new listener gets the current list first, then each change.
  Stream<List<UploadJob>> get jobs;

  /// The jobs right now, oldest first: the first value of [jobs], without
  /// listening.
  List<UploadJob> get currentJobs;

  /// Sends [file] as a [type] document.
  ///
  /// With no connection, a running passport job (uploading or done) when
  /// [type] is the passport, or an attachment that would pass the most the
  /// student may keep, nothing is sent and [file]'s temporary copy is
  /// discarded (see [UploadStartResult]). A failed passport job doesn't block:
  /// it is replaced by the new one and its file is discarded, unless it is
  /// [file] itself. Offline, the failed job stays, so Retry is still
  /// possible. Attachments never replace one another: each start is a new
  /// job.
  Future<UploadStartResult> start(DocumentType type, PickedFile file);

  /// Sends the failed job [jobId]'s file again; the same file, no new pick.
  ///
  /// Does nothing unless that job has failed, and not for a job that failed
  /// with the attachment limit. An attachment first reloads the list: a file
  /// of the same name that wasn't there when the job started means the reply
  /// was lost after the server took it, so the job ends as uploaded and
  /// nothing is sent (research R7a). The future ends when that check does,
  /// not when the send does.
  Future<void> retry(int jobId);

  /// Stops the job [jobId] and removes it, discarding its temporary file.
  Future<void> cancel(int jobId);

  /// Removes the failed job [jobId], discarding its temporary file.
  ///
  /// Does nothing unless that job has failed.
  Future<void> dismiss(int jobId);
}
