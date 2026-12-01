import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:equatable/equatable.dart';

/// Where an upload is (spec 007, data-model §2.1).
///
/// The cases carry the `UploadJob` prefix so they don't clash with core's
/// `UploadOutcome` cases (`UploadCancelled`).
sealed class UploadJobState extends Equatable {
  const UploadJobState();

  @override
  List<Object?> get props => const [];
}

/// The file is being checked and reduced.
final class UploadJobPreparing extends UploadJobState {
  /// Creates an [UploadJobPreparing].
  const UploadJobPreparing();
}

/// The file is being sent.
final class UploadJobUploading extends UploadJobState {
  /// Creates an [UploadJobUploading].
  const UploadJobUploading();
}

/// The server took the file; the job leaves once the list reloads.
final class UploadJobDone extends UploadJobState {
  /// Creates an [UploadJobDone].
  const UploadJobDone();
}

/// The upload failed; the file is kept for Retry.
final class UploadJobFailed extends UploadJobState {
  /// Creates an [UploadJobFailed] for [failure].
  const UploadJobFailed(this.failure);

  /// Why it failed.
  final UploadFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The student cancelled; the job is removed.
final class UploadJobCancelled extends UploadJobState {
  /// Creates an [UploadJobCancelled].
  const UploadJobCancelled();
}

/// The upload of one file (spec 007, data-model §2.1): at most one passport
/// job, any number of attachment jobs.
class UploadJob extends Equatable {
  /// Creates an [UploadJob].
  const UploadJob({
    required this.id,
    required this.type,
    required this.fileName,
    required this.state,
    this.progress,
    this.attachmentIdsAtStart = const {},
  });

  /// This job's id, unique among the jobs of the session. It names the job
  /// to retry, cancel and dismiss; it is not the server's file id.
  final int id;

  /// What the file is uploaded as.
  final DocumentType type;

  /// The name of the file being sent.
  final String fileName;

  /// How much is sent, from 0 to 1; null when unknown.
  final double? progress;

  /// Where the upload is.
  final UploadJobState state;

  /// The ids of the attachments listed when this job started, so a Retry
  /// can tell a file that arrived while the reply was lost (research R7a).
  /// Empty for a passport job. Ids only, never names.
  final Set<int> attachmentIdsAtStart;

  @override
  List<Object?> get props => [
    id,
    type,
    fileName,
    progress,
    state,
    attachmentIdsAtStart,
  ];

  // The file name is the student's personal data (FR-030).
  @override
  String toString() =>
      'UploadJob(id: $id, type: ${type.name}, progress: $progress, '
      'state: $state)';
}
