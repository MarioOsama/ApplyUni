import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';

/// How many attachment places the student holds: the attachments the server
/// lists plus the attachment [jobs] that will take a place (spec 007,
/// research R7a).
///
/// A job holds a place while it uploads, is done (its file isn't listed
/// until the reload) or failed and kept for Retry. A cancelled job is on its
/// way out, and a job that failed with [UploadFailure.attachmentLimit] has no
/// Retry, so neither holds one. Passport jobs never do.
///
/// One function for the store, D.2 and the upload flow, so the sheet and
/// `start` can't disagree.
int attachmentPlacesHeld(DocumentsStatus status, Iterable<UploadJob> jobs) =>
    status.attachments.length + jobs.where(_holdsAttachmentPlace).length;

/// Whether one more attachment would pass the most the server lets the
/// student keep (see [attachmentPlacesHeld]).
bool attachmentLimitReached(DocumentsStatus status, Iterable<UploadJob> jobs) =>
    attachmentPlacesHeld(status, jobs) >= status.maxAttachments;

bool _holdsAttachmentPlace(UploadJob job) {
  if (job.type != DocumentType.attachment) return false;
  return switch (job.state) {
    UploadJobCancelled() => false,
    UploadJobFailed(failure: UploadFailure.attachmentLimit) => false,
    _ => true,
  };
}
