import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:fpdart/fpdart.dart';

/// The student's documents (a passport and up to ten attachments), kept for
/// the life of the session (spec 007, data-model §2.3).
///
/// Nothing here throws: failures come back as the left side.
///
/// There is no upload method. `ApiClient.upload` takes dio's `CancelToken`,
/// which the domain can't import, so uploads go through the `DocumentUploads`
/// contract (start, retry, cancel, dismiss and watch, with no tokens). Its
/// data-layer store owns the tokens and calls the data source directly.
abstract interface class DocumentsRepository {
  /// What the student has uploaded.
  ///
  /// With [refresh] false, the copy in memory when there is one; otherwise,
  /// and always with [refresh] true, a new request. A failure is `Left`
  /// (a 404 is `ServerFailure(404)`: prod has no documents service, FR-023a).
  Future<Either<Failure, DocumentsStatus>> getStatus({bool refresh = false});

  /// The bytes of the file with the server id [id], for the preview.
  ///
  /// A 404 (the file is gone) refreshes the session's copy and comes back as
  /// `ServerFailure(404)`: the preview shows that the file can't be shown.
  Future<Either<Failure, DocumentContent>> fetchContent(int id);

  /// Removes the file with the server id [id].
  ///
  /// On success the file leaves the session's copy and [statusChanges] emits
  /// the status without it, so a listener needs no request of its own. A 404
  /// means the file is already gone: the copy is refreshed and the call
  /// succeeds. Any other failure leaves the copy, and what [statusChanges]
  /// last said, as they were.
  Future<Either<Failure, Unit>> deleteDocument(int id);

  /// The status after every successful reload, as a broadcast stream.
  Stream<DocumentsStatus> get statusChanges;
}
