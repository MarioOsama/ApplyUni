import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:dio/dio.dart';

/// One send of one file, as the upload store keeps it (spec 007, research
/// R7).
///
/// A retry makes a new run for the same job id, so a late reply of the old
/// one is told apart by identity. The run owns the dio [token] and the
/// picked [file]; the [job] is what listeners see.
class UploadRun {
  /// Creates the first run of job [id] for [file].
  ///
  /// [attachmentIdsAtStart] are the ids of the attachments listed when the
  /// job started, and [startListKnown] whether that list could be read: when
  /// it couldn't, the check before Retry can't tell a file that was already
  /// there from one that arrived, so it is skipped.
  UploadRun({
    required this.id,
    required this.type,
    required this.file,
    required Set<int> attachmentIdsAtStart,
    required this.startListKnown,
  }) : job = UploadJob(
         id: id,
         type: type,
         fileName: file.name,
         state: const UploadJobUploading(),
         attachmentIdsAtStart: attachmentIdsAtStart,
       );

  /// The run that sends [old]'s file again, under the same job id and with
  /// the same list of ids seen at the start.
  UploadRun.retryOf(UploadRun old)
    : id = old.id,
      type = old.type,
      file = old.file,
      startListKnown = old.startListKnown,
      job = UploadJob(
        id: old.id,
        type: old.type,
        fileName: old.file.name,
        state: const UploadJobUploading(),
        attachmentIdsAtStart: old.job.attachmentIdsAtStart,
      );

  /// The job's id, kept by every retry.
  final int id;

  /// What the file is uploaded as.
  final DocumentType type;

  /// The prepared file, a temporary copy.
  final PickedFile file;

  /// Whether the list of attachments was known when the job started.
  final bool startListKnown;

  /// Cancels the request in flight.
  final CancelToken token = CancelToken();

  /// What listeners see.
  UploadJob job;

  /// The whole percent last shown; null before the first and from 100 %.
  int? percent;

  /// This run's job in [state], with [progress] when it has one.
  UploadJob jobIn(UploadJobState state, {double? progress}) => UploadJob(
    id: id,
    type: type,
    fileName: file.name,
    progress: progress,
    state: state,
    attachmentIdsAtStart: job.attachmentIdsAtStart,
  );

  /// Whether [status] lists this run's file as a new attachment: the same
  /// name (compared exactly) under an id that wasn't listed when the job
  /// started. It means the server took the file and the reply was lost.
  bool arrivedIn(DocumentsStatus status) => status.attachments.any(
    (attachment) =>
        attachment.fileName == file.name &&
        !job.attachmentIdsAtStart.contains(attachment.id),
  );
}
