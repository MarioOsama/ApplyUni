import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/domain/entities/attachment_limit.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'documents_state.freezed.dart';

/// My documents (D.1, D.10 – D.13; spec 007 US4).
///
/// The generated `toString` prints the status and the uploads through their
/// own `toString`s, which hold no file names (FR-030).
@freezed
sealed class DocumentsState with _$DocumentsState {
  /// The documents are loading (D.11).
  const factory DocumentsState.loading() = DocumentsLoading;

  /// The documents are known (D.1, or D.10 when [DocumentsLoadedX.isEmpty]).
  ///
  /// [uploads] are the uploads in progress, one job per file, oldest first.
  /// [offline] is true
  /// while the phone has no connection: the list stays, and uploading and
  /// deleting are disabled. [deleting] holds the server ids of the files whose
  /// delete request is running (data-model's transient `deleting`): their
  /// trash is disabled until the answer comes.
  const factory DocumentsState.loaded({
    required DocumentsStatus status,
    @Default(<UploadJob>[]) List<UploadJob> uploads,
    @Default(false) bool offline,
    @Default(<int>{}) Set<int> deleting,
  }) = DocumentsLoaded;

  /// The load failed for another reason than the connection (D.12). A 404
  /// lands here too: prod has no documents service yet.
  const factory DocumentsState.failure(Failure failure) = DocumentsFailure;

  /// The load failed with no connection (D.13).
  const factory DocumentsState.offline() = DocumentsOffline;
}

/// What D.1 and D.10 ask of a loaded list: the groups' data, derived from the
/// status and the uploads.
extension DocumentsLoadedX on DocumentsLoaded {
  /// The uploads that draw a row: a cancelled job is on its way out and
  /// doesn't.
  List<UploadJob> get shownUploads => [
    for (final job in uploads)
      if (job.state is! UploadJobCancelled) job,
  ];

  /// The passport's upload, when there is one.
  UploadJob? get passportJob => shownUploads
      .where((job) => job.type == DocumentType.passport)
      .firstOrNull;

  /// The attachment uploads, oldest first: rows after the listed files.
  List<UploadJob> get attachmentJobs => [
    for (final job in shownUploads)
      if (job.type == DocumentType.attachment) job,
  ];

  /// The listed passport; null while there is none.
  StoredDocument? get passport => status.passport;

  /// The listed attachments, oldest first. Same names stay separate files.
  List<StoredDocument> get attachments => status.attachments;

  /// How many attachments are listed, for the group's "{n} files" counter;
  /// the uploads still running are not counted.
  int get attachmentCount => status.attachments.length;

  /// Whether a passport replacement is going up: it makes the stored
  /// passport's trash and D.2's Passport option disabled. A failed job is
  /// idle, since a new pick replaces it.
  bool get passportUploading => switch (passportJob) {
    null => false,
    UploadJob(:final state) => state is! UploadJobFailed,
  };

  /// Whether one more attachment would pass the most the student may keep
  /// (listed ones plus the uploads that hold a place, research R7a): D.2's
  /// Attachment option is disabled and says why.
  bool get attachmentsAtLimit => attachmentLimitReached(status, uploads);

  /// The types D.2 shows disabled.
  Set<DocumentType> get disabledTypes => {
    if (passportUploading) DocumentType.passport,
    if (attachmentsAtLimit) DocumentType.attachment,
  };

  /// Whether there is nothing to list: no file and no upload in progress
  /// (D.10).
  bool get isEmpty =>
      status.passport == null &&
      status.attachments.isEmpty &&
      shownUploads.isEmpty;
}

/// What the route and D.2 ask of any state of the list.
extension DocumentsStateX on DocumentsState {
  /// Whether no upload is going up for [type], so a preview of one of its
  /// files may offer Replace and an enabled trash. Only the passport has a
  /// replacement; attachments are never blocked by other uploads.
  bool isIdleFor(DocumentType type) => switch (this) {
    DocumentsLoaded(:final passportUploading) =>
      type != DocumentType.passport || !passportUploading,
    _ => true,
  };
}
