import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/cancel_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/dismiss_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/retry_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/upload_job_params.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_uploads_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/delete_outcome.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'delete_outcome.dart';
export 'documents_state.dart';

/// My documents (D.1, D.10 – D.13; spec 007 US4, data-model §2.4).
///
/// [load] reads the passport and the attachments through the loading state;
/// [refresh] (the pull) asks the server again and keeps the list on screen
/// meanwhile. Three streams keep a loaded list current without a request: a
/// new status from [WatchDocumentsStatusUseCase] replaces the files, the
/// uploads from [WatchUploadsUseCase] (one job per file) feed `uploads`, and
/// the connection
/// from [WatchConnectivityUseCase] sets `offline`, which only disables
/// uploading and deleting: coming back online does not reload.
///
/// [retryUpload], [cancelUpload] and [dismissUpload] act on one upload row,
/// by its job id; the state follows through the uploads stream, never from
/// their results. An attachment's Retry first checks the list for a file
/// that arrived while the reply was lost, inside the store (research R7a): a
/// job that ended as uploaded leaves its row and the list shows the file
/// once, with no message.
///
/// [delete] removes a stored file by its id and answers with a
/// [DeleteOutcome]. The new
/// list comes from the repository's status stream, which the cubit already
/// follows, so a delete makes no request of its own to read it again.
///
/// A status that arrives while the state is `failure` or `offline` shows
/// the list: it is fresh data from the server, so it beats the error. While
/// the state is `loading` it is ignored; the load's own answer follows.
class DocumentsCubit extends Cubit<DocumentsState> {
  /// Creates the cubit. Call [load] to read the documents.
  DocumentsCubit({
    required GetDocumentsStatusUseCase getStatus,
    required WatchDocumentsStatusUseCase watchStatus,
    required WatchUploadsUseCase watchUploads,
    required RetryUploadUseCase retryUpload,
    required CancelUploadUseCase cancelUpload,
    required DismissUploadUseCase dismissUpload,
    required DeleteDocumentUseCase deleteDocument,
    required WatchConnectivityUseCase watchConnectivity,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _getStatus = getStatus,
       _retryUpload = retryUpload,
       _cancelUpload = cancelUpload,
       _dismissUpload = dismissUpload,
       _deleteDocument = deleteDocument,
       _getConnectivity = getConnectivity,
       super(const DocumentsState.loading()) {
    _subscriptions = [
      watchStatus(const NoParams()).listen(_onStatus),
      watchUploads(const NoParams()).listen(_onUploads),
      watchConnectivity(const NoParams()).listen(_onConnectivity),
    ];
  }

  final GetDocumentsStatusUseCase _getStatus;
  final RetryUploadUseCase _retryUpload;
  final CancelUploadUseCase _cancelUpload;
  final DismissUploadUseCase _dismissUpload;
  final DeleteDocumentUseCase _deleteDocument;
  final GetConnectivityStatusUseCase _getConnectivity;
  late final List<StreamSubscription<Object?>> _subscriptions;

  // The latest of each stream, kept while the state is not `loaded`, so a
  // list shown later starts with them.
  List<UploadJob> _uploads = const [];
  bool _offline = false;
  // The files (by id) whose delete is running. A field, like the two above,
  // so a status or a refresh that rebuilds the loaded state keeps their trash
  // disabled.
  Set<int> _deleting = const {};

  // Each load, refresh and close takes a new number; an answer for an older
  // one is dropped.
  int _generation = 0;

  /// Reads the documents, through the loading state.
  ///
  /// Try again (D.12, D.13) calls it too. Always passes through `loading`
  /// first, so a cubit that outlived a sign-out never shows the previous
  /// student's list.
  Future<void> load() => _load(refresh: false);

  // [refresh] false lets the repository answer from its copy in memory;
  // true always asks the server.
  Future<void> _load({required bool refresh}) async {
    final generation = ++_generation;
    emit(const DocumentsState.loading());
    if (await _isOffline()) {
      if (_isCurrent(generation)) emit(const DocumentsState.offline());
      return;
    }
    final result = await _getStatus(GetDocumentsStatusParams(refresh: refresh));
    if (!_isCurrent(generation)) return;
    switch (result) {
      case Right(value: final status):
        emit(_loaded(status));
      // The session handler signs the student out; no error state. The
      // loading state stays under it until the router replaces the page.
      case Left(value: UnauthorizedFailure()):
        break;
      // Only a lost connection reads as offline; a timeout, or a 404 from a
      // server with no documents service, is an error with Try again.
      case Left(value: NetworkFailure()):
        emit(const DocumentsState.offline());
      case Left(value: final failure):
        emit(DocumentsState.failure(failure));
    }
  }

  /// Pull to refresh: asks the server again and keeps the list on screen
  /// until it answers. The future ends then.
  ///
  /// A pull that fails leaves the list as it was, with no message: the pull's
  /// own spinner ending is the answer, and a 401 is the session handler's.
  /// Called while no list shows (empty is a list; this means error, offline
  /// or loading), it shows what [load] shows but asks the server too: a
  /// pull must never read only the copy in memory.
  Future<void> refresh() async {
    final current = state;
    if (current is! DocumentsLoaded) return _load(refresh: true);
    final generation = ++_generation;
    if (await _isOffline()) return;
    final result = await _getStatus(
      const GetDocumentsStatusParams(refresh: true),
    );
    if (!_isCurrent(generation)) return;
    if (result case Right(value: final status)) emit(_loaded(status));
  }

  /// Sends the failed upload [jobId] again (D.5's Retry).
  ///
  /// Returns false, and sends nothing, while the phone is offline: the page
  /// says so in a snackbar, and the failed row stays for a later try. A job
  /// the attachment limit stopped has no Retry (its row shows none), so a
  /// stray call for it does nothing.
  Future<bool> retryUpload(int jobId) async {
    if (_stoppedByLimit(jobId)) return true;
    if (_offline || await _isOffline()) return false;
    await _retryUpload(UploadJobParams(jobId));
    return true;
  }

  /// Stops the upload [jobId] under way (D.4's close button).
  Future<void> cancelUpload(int jobId) async {
    await _cancelUpload(UploadJobParams(jobId));
  }

  /// Removes the failed upload [jobId]'s row (D.5's close button).
  Future<void> dismissUpload(int jobId) async {
    await _dismissUpload(UploadJobParams(jobId));
  }

  bool _stoppedByLimit(int jobId) => _uploads.any(
    (job) =>
        job.id == jobId &&
        switch (job.state) {
          UploadJobFailed(failure: UploadFailure.attachmentLimit) => true,
          _ => false,
        },
  );

  /// Removes the file with the server id [id] (D.8 confirmed).
  ///
  /// [DeleteOutcome.ignored] without a call when no list is loaded or the
  /// file is already being deleted; [DeleteOutcome.offline] without a call
  /// when the phone has no connection. While the request runs the file is in
  /// `deleting`, and leaves it afterwards whatever the answer. On success
  /// nothing is read again: the repository's status stream brings the list
  /// without the file. A 401 is [DeleteOutcome.signedOut], with no message;
  /// any other failure is [DeleteOutcome.failed] and the row stays. A cubit
  /// closed meanwhile still answers, and emits nothing.
  Future<DeleteOutcome> delete(int id) async {
    if (state is! DocumentsLoaded || _deleting.contains(id)) {
      return DeleteOutcome.ignored;
    }
    if (_offline || await _isOffline()) return DeleteOutcome.offline;
    // The connectivity check awaited: another tap or a reload may have come.
    if (isClosed || state is! DocumentsLoaded || _deleting.contains(id)) {
      return DeleteOutcome.ignored;
    }
    _setDeleting({..._deleting, id});
    final result = await _deleteDocument(id);
    _setDeleting({..._deleting}..remove(id));
    return switch (result) {
      Right() => DeleteOutcome.deleted,
      Left(value: UnauthorizedFailure()) => DeleteOutcome.signedOut,
      Left() => DeleteOutcome.failed,
    };
  }

  void _setDeleting(Set<int> deleting) {
    _deleting = deleting;
    if (isClosed) return;
    // Read again: the state may have changed during the await.
    if (state case final DocumentsLoaded loaded) {
      emit(loaded.copyWith(deleting: deleting));
    }
  }

  DocumentsLoaded _loaded(DocumentsStatus status) => DocumentsLoaded(
    status: status,
    uploads: _uploads,
    offline: _offline,
    deleting: _deleting,
  );

  void _onStatus(DocumentsStatus status) {
    if (isClosed || state is DocumentsLoading) return;
    emit(_loaded(status));
  }

  void _onUploads(List<UploadJob> uploads) {
    _uploads = uploads;
    if (isClosed) return;
    if (state case final DocumentsLoaded loaded) {
      emit(loaded.copyWith(uploads: uploads));
    }
  }

  void _onConnectivity(ConnectivityStatus status) {
    _offline = status == ConnectivityStatus.offline;
    if (isClosed) return;
    if (state case final DocumentsLoaded loaded) {
      emit(loaded.copyWith(offline: _offline));
    }
  }

  Future<bool> _isOffline() async {
    final status = await _getConnectivity(const NoParams());
    return status.getOrElse((_) => ConnectivityStatus.online) ==
        ConnectivityStatus.offline;
  }

  bool _isCurrent(int generation) => !isClosed && generation == _generation;

  @override
  Future<void> close() async {
    // Invalidates every pending answer.
    _generation++;
    await Future.wait(_subscriptions.map((s) => s.cancel()));
    return super.close();
  }
}
