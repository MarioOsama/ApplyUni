import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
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
  /// [uploads] are the uploads in progress, by slot. [offline] is true
  /// while the phone has no connection: the list stays, and uploading and
  /// deleting are disabled. [deleting] holds the slots whose delete request
  /// is running (data-model's transient `deleting(type)`): their trash is
  /// disabled until the answer comes.
  const factory DocumentsState.loaded({
    required DocumentsStatus status,
    @Default(<DocumentType, UploadJob>{}) Map<DocumentType, UploadJob> uploads,
    @Default(false) bool offline,
    @Default(<DocumentType>{}) Set<DocumentType> deleting,
  }) = DocumentsLoaded;

  /// The load failed for another reason than the connection (D.12). A 404
  /// lands here too: prod has no documents service yet.
  const factory DocumentsState.failure(Failure failure) = DocumentsFailure;

  /// The load failed with no connection (D.13).
  const factory DocumentsState.offline() = DocumentsOffline;
}

/// What D.10 asks of a loaded list.
extension DocumentsLoadedX on DocumentsLoaded {
  /// Whether there is nothing to list: both slots empty and no upload in
  /// progress (D.10). A cancelled job is on its way out and doesn't count.
  bool get isEmpty =>
      status.passport == null &&
      status.attachment == null &&
      uploads.values.every((job) => job.state is UploadJobCancelled);
}
