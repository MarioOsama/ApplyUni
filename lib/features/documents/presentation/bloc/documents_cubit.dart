import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_uploads_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'documents_state.dart';

/// My documents (D.1, D.10 – D.13; spec 007 US4, data-model §2.4).
///
/// [load] reads the two slots through the loading state; [refresh] (the
/// pull) asks the server again and keeps the list on screen meanwhile.
/// Three streams keep a loaded list current without a request: a new
/// status from [WatchDocumentsStatusUseCase] replaces the slots, the
/// uploads from [WatchUploadsUseCase] feed `uploads`, and the connection
/// from [WatchConnectivityUseCase] sets `offline`, which only disables
/// uploading and deleting: coming back online does not reload.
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
    required WatchConnectivityUseCase watchConnectivity,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _getStatus = getStatus,
       _getConnectivity = getConnectivity,
       super(const DocumentsState.loading()) {
    _subscriptions = [
      watchStatus(const NoParams()).listen(_onStatus),
      watchUploads(const NoParams()).listen(_onUploads),
      watchConnectivity(const NoParams()).listen(_onConnectivity),
    ];
  }

  final GetDocumentsStatusUseCase _getStatus;
  final GetConnectivityStatusUseCase _getConnectivity;
  late final List<StreamSubscription<Object?>> _subscriptions;

  // The latest of each stream, kept while the state is not `loaded`, so a
  // list shown later starts with them.
  Map<DocumentType, UploadJob> _uploads = const {};
  bool _offline = false;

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

  DocumentsLoaded _loaded(DocumentsStatus status) =>
      DocumentsLoaded(status: status, uploads: _uploads, offline: _offline);

  void _onStatus(DocumentsStatus status) {
    if (isClosed || state is DocumentsLoading) return;
    emit(_loaded(status));
  }

  void _onUploads(Map<DocumentType, UploadJob> uploads) {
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
