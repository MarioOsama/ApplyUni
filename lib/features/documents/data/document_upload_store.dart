import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/picked_file_discarder.dart';
import 'package:apply_uni_app/features/documents/data/upload_error_mapper.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:dio/dio.dart';

/// Runs the student's uploads, one per [DocumentType], for the life of the
/// app (spec 007, research R7, data-model §2.3).
///
/// A job lives here, not in a screen, so leaving My documents doesn't stop
/// an upload. It owns each job's dio `CancelToken` and temporary file: a job
/// that ends (done, cancelled, dismissed, the session ending) deletes its
/// file (FR-020), and once no job is left the file picker's cache is wiped
/// too.
///
/// A type whose job failed doesn't block the next pick: [start] on it drops
/// the failed job, deletes its file (unless it is the very file given) and
/// runs the new one. Only a running job (uploading or done) makes [start]
/// refuse with `busy`.
///
/// As a [UserDataScope] it cancels everything on sign-out and on expiry: an
/// upload must not outlive the session that started it.
class DocumentUploadStore implements DocumentUploads, UserDataScope {
  /// Creates the store.
  DocumentUploadStore({
    required DocumentsRemoteDataSource remote,
    required DocumentsRepository repository,
    required PickedFileDiscarder discarder,
    required ConnectivityService connectivity,
    required AppLogger logger,
  }) : _remote = remote,
       _repository = repository,
       _discarder = discarder,
       _connectivity = connectivity,
       _logger = logger;

  final DocumentsRemoteDataSource _remote;
  final DocumentsRepository _repository;
  final PickedFileDiscarder _discarder;
  final ConnectivityService _connectivity;
  final AppLogger _logger;

  // Sync, so a listener sees a change in the order it happened.
  final StreamController<Map<DocumentType, UploadJob>> _changes =
      StreamController<Map<DocumentType, UploadJob>>.broadcast(sync: true);

  final Map<DocumentType, _Run> _runs = {};

  @override
  Stream<Map<DocumentType, UploadJob>> get jobs => Stream.multi((listener) {
    listener.add(_snapshot());
    final subscription = _changes.stream.listen(listener.add);
    listener.onCancel = subscription.cancel;
  });

  @override
  Future<UploadStartResult> start(DocumentType type, PickedFile file) async {
    if (_isRunning(type)) return _refuseBusy(type, file);
    if (await _connectivity.currentStatus() == ConnectivityStatus.offline) {
      // A failed job and its file stay: Retry may still work later.
      await _discarder.discard(file);
      return UploadStartResult.offline;
    }
    // Another start for this type may have registered while we waited.
    if (_isRunning(type)) return _refuseBusy(type, file);
    // A failed job doesn't block a new pick: the student chose another file
    // over Retry, so the new job takes its slot and the old file goes.
    final failed = _runs[type];

    final run = _Run(
      type: type,
      file: file,
      job: UploadJob(
        type: type,
        fileName: file.name,
        state: const UploadJobUploading(),
      ),
    );
    _runs[type] = run;
    _emit();
    // The send runs in the store; the caller doesn't wait for it.
    unawaited(_send(run));
    // The picker's cache stays: the new job's file may live in it.
    if (failed != null && failed.file.path != file.path) {
      await _discarder.discard(failed.file);
    }
    return UploadStartResult.started;
  }

  @override
  Future<void> retry(DocumentType type) async {
    final old = _runs[type];
    if (old == null || old.job.state is! UploadJobFailed) return;
    // A new run, so nothing from the failed one can touch it.
    final run = _Run(
      type: type,
      file: old.file,
      job: UploadJob(
        type: type,
        fileName: old.file.name,
        state: const UploadJobUploading(),
      ),
    );
    _runs[type] = run;
    _emit();
    unawaited(_send(run));
  }

  @override
  Future<void> cancel(DocumentType type) async {
    final run = _runs[type];
    if (run == null) return;
    if (run.job.state is UploadJobFailed) return _remove(run);
    // The job leaves when the call ends with a cancel, so the file isn't
    // deleted while dio may still be reading it.
    if (run.job.state is UploadJobUploading) run.token.cancel();
  }

  @override
  Future<void> dismiss(DocumentType type) async {
    final run = _runs[type];
    if (run == null || run.job.state is! UploadJobFailed) return;
    await _remove(run);
  }

  @override
  Future<void> onSignedOut() => _clear();

  @override
  Future<void> onSessionExpired() => _clear();

  Future<UploadStartResult> _refuseBusy(
    DocumentType type,
    PickedFile file,
  ) async {
    // The retry path may hand back the file the job already holds.
    if (_runs[type]?.file.path != file.path) await _discarder.discard(file);
    return UploadStartResult.busy;
  }

  Future<void> _send(_Run run) async {
    try {
      await _remote.upload(
        type: run.type,
        file: run.file,
        onProgress: (progress) => _onProgress(run, progress),
        cancelToken: run.token,
      );
    } on Object catch (error) {
      if (_isCurrent(run)) await _onError(run, error);
      return;
    }
    // A reply that comes after a sign-out belongs to nobody.
    if (_isCurrent(run)) await _onDone(run);
  }

  void _onProgress(_Run run, UploadProgress progress) {
    if (!_isCurrent(run) || run.job.state is! UploadJobUploading) return;
    final fraction = progress.fraction;
    // From 100% the bar waits for the reply, so it goes back to "no
    // number" (research R7).
    final value = fraction == null || fraction >= 1 ? null : fraction;
    final percent = value == null ? null : (value * 100).floor();
    if (percent == run.percent) return;
    run
      ..percent = percent
      ..job = UploadJob(
        type: run.type,
        fileName: run.file.name,
        progress: value,
        state: const UploadJobUploading(),
      );
    _emit();
  }

  Future<void> _onDone(_Run run) async {
    run.job = UploadJob(
      type: run.type,
      fileName: run.file.name,
      state: const UploadJobDone(),
    );
    _emit();
    // The list is the truth: reload it before the job leaves.
    final reloaded = await _repository.getStatus(refresh: true);
    if (reloaded.isLeft()) {
      // The job still leaves: a stuck "done" row is worse, and a pull to
      // refresh fixes the list.
      _logger.warning('${run.type.name} upload done: the reload failed');
    }
    if (_isCurrent(run)) await _remove(run);
  }

  Future<void> _onError(_Run run, Object error) async {
    final attempt = uploadAttemptOf(error, _logger, type: run.type);
    switch (attempt) {
      case UploadAttemptCancelled():
        await _remove(run);
      case UploadAttemptFailed(failure: UploadFailure.sessionExpired):
        // The session flow runs on its own; nothing here is worth keeping.
        _logger.warning('${run.type.name} upload ended: session expired');
        await _remove(run);
      case UploadAttemptFailed(:final failure):
        _logger.warning('${run.type.name} upload failed: ${failure.name}');
        run.job = UploadJob(
          type: run.type,
          fileName: run.file.name,
          // The last bar stays, for D.5's partial bar.
          progress: run.job.progress,
          state: UploadJobFailed(failure),
        );
        _emit();
      case UploadAttemptDone():
        await _onDone(run);
    }
  }

  Future<void> _remove(_Run run) async {
    if (!_isCurrent(run)) return;
    _runs.remove(run.type);
    _emit();
    await _discarder.discard(run.file);
    // The picker's cache holds every picked file, so it goes only when no
    // other job needs its file.
    if (_runs.isEmpty) await _discarder.clearPickerCache();
  }

  Future<void> _clear() async {
    final runs = _runs.values.toList();
    _runs.clear();
    if (runs.isNotEmpty) _emit();
    for (final run in runs) {
      run.token.cancel();
      await _discarder.discard(run.file);
    }
    await _discarder.clearPickerCache();
  }

  // A job that is uploading or done; a failed one is not running.
  bool _isRunning(DocumentType type) {
    final run = _runs[type];
    return run != null && run.job.state is! UploadJobFailed;
  }

  bool _isCurrent(_Run run) => identical(_runs[run.type], run);

  Map<DocumentType, UploadJob> _snapshot() => Map.unmodifiable({
    for (final MapEntry(:key, :value) in _runs.entries) key: value.job,
  });

  void _emit() => _changes.add(_snapshot());
}

/// One send of one slot's file. A retry makes a new one, so a late reply of
/// the old one is told apart by identity.
class _Run {
  _Run({required this.type, required this.file, required this.job});

  final DocumentType type;
  final PickedFile file;
  final CancelToken token = CancelToken();

  UploadJob job;

  /// The whole percent last shown; null before the first and from 100 %.
  int? percent;
}
