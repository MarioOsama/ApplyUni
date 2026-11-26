import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:fpdart/fpdart.dart';

/// The student's two documents, kept for the life of the session (spec 007,
/// data-model §2.3).
///
/// Nothing here throws: failures come back as the left side.
///
/// There is no upload method. `ApiClient.upload` takes dio's `CancelToken`,
/// which the domain can't import, so uploads go through the `DocumentUploads`
/// contract (T041: start, retry, cancel, dismiss, watch, by [DocumentType],
/// with no tokens). Its data-layer store owns the tokens and calls the data
/// source directly.
abstract interface class DocumentsRepository {
  /// What the student has uploaded.
  ///
  /// With [refresh] false, the copy in memory when there is one; otherwise,
  /// and always with [refresh] true, a new request. A failure is `Left`
  /// (a 404 is `ServerFailure(404)`: prod has no documents service, FR-023a).
  Future<Either<Failure, DocumentsStatus>> getStatus({bool refresh = false});

  /// The bytes of the file in the [type] slot, for the preview.
  ///
  /// PROVISIONAL: the API has no download yet (research R9).
  Future<Either<Failure, DocumentContent>> fetchContent(DocumentType type);

  /// Removes the file in the [type] slot.
  ///
  /// On success the file leaves the session's copy and [statusChanges] emits
  /// the status without it, so a listener needs no request of its own. A
  /// failure leaves the copy, and what [statusChanges] last said, as they
  /// were.
  ///
  /// Waits for the backend's delete endpoint (research R15).
  Future<Either<Failure, Unit>> deleteDocument(DocumentType type);

  /// The status after every successful reload, as a broadcast stream.
  Stream<DocumentsStatus> get statusChanges;
}
