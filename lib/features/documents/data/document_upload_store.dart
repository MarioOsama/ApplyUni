import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/picked_file_discarder.dart';
import 'package:apply_uni_app/features/documents/data/upload_error_mapper.dart';
import 'package:apply_uni_app/features/documents/data/upload_run.dart';
import 'package:apply_uni_app/features/documents/domain/entities/attachment_limit.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Runs the student's uploads, one job per file, for the life of the app
/// (spec 007, research R7 and R7a).
///
/// A job lives here, not in a screen, so leaving My documents doesn't stop
/// an upload. At most one passport job runs (a new passport replaces the
/// stored one); any number of attachment jobs run at once, up to the most
/// the server lets the student keep. The store owns each job's dio
/// `CancelToken` and temporary file: a job that ends (done, cancelled,
/// dismissed, the session ending) deletes its file (FR-020), and once no job
/// is left the file picker's cache is wiped too.
///
/// A failed passport job doesn't block the next pick: [start] drops it,
/// deletes its file (unless it is the very file given) and runs the new one.
/// A running passport job (uploading or done) makes [start] refuse with
/// `busy`; an attachment that would pass the limit makes it refuse with
/// `limitReached`, the rule [attachmentLimitReached] states.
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
  final StreamController<List<UploadJob>> _changes =
      StreamController<List<UploadJob>>.broadcast(sync: true);

  // By job id, oldest first: a retry replaces its run under the same key,
  // so its row keeps its place.
  final Map<int, UploadRun> _runs = {};

  // The attachment jobs whose list reload before Retry is running, so a
  // second Retry tap acts on nothing.
  final Set<int> _retrying = {};

  // Each job takes the next number; a retry keeps its job's.
  int _lastJobId = 0;

  @override
  Stream<List<UploadJob>> get jobs => Stream.multi((listener) {
    listener.add(_snapshot());
    final subscription = _changes.stream.listen(listener.add);
    listener.onCancel = subscription.cancel;
  });

  @override
  List<UploadJob> get currentJobs => _snapshot();

  @override
  Future<UploadStartResult> start(DocumentType type, PickedFile file) async {
    // The list the limit counts against. Only attachments need it; if it
    // can't be read now the upload goes ahead on the jobs alone and the
    // server's 400 is the safety net (R7a).
    final status = type == DocumentType.attachment ? await _listed() : null;
    var refusal = _refusal(type, status);
    if (refusal != null) return _refuse(file, refusal);
    if (await _connectivity.currentStatus() == ConnectivityStatus.offline) {
      // A failed job and its file stay: Retry may still work later.
      await _discarder.discard(file);
      return UploadStartResult.offline;
    }
    // Another start may have registered while we waited. Nothing awaits
    // between this check and the registration below.
    refusal = _refusal(type, status);
    if (refusal != null) return _refuse(file, refusal);

    // A failed passport job doesn't block a new pick: the student chose
    // another file over Retry, so the new job takes its place and the old
    // file goes.
    final failed = type == DocumentType.passport ? _passportRun : null;
    if (failed != null) _runs.remove(failed.id);
    final run = UploadRun(
      id: ++_lastJobId,
      type: type,
      file: file,
      attachmentIdsAtStart: {
        ...?status?.attachments.map((attachment) => attachment.id),
      },
      startListKnown: type == DocumentType.passport || status != null,
    );
    _runs[run.id] = run;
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
  Future<void> retry(int jobId) async {
    final old = _runs[jobId];
    if (old == null || !_isRetryable(old)) return;
    if (old.type == DocumentType.attachment && old.startListKnown) {
      // A reply lost after the server took the file would make a second
      // copy: look at the list first (R7a).
      if (!_retrying.add(jobId)) return;
      try {
        final reloaded = await _repository.getStatus(refresh: true);
        // Cancelled, dismissed or cleared while the list loaded.
        if (!_isCurrent(old)) return;
        switch (reloaded) {
          case Left():
            // The job stays failed, as it was; Retry is still there.
            _logger.warning(
              '${old.type.name} retry stopped: the check could not run',
            );
            return;
          case Right(value: final status) when old.arrivedIn(status):
            await _endAsUploaded(old);
            return;
          case Right():
            break;
        }
      } finally {
        _retrying.remove(jobId);
      }
    }
    // A new run, so nothing from the failed one can touch it. No await sits
    // between the check above and here.
    final run = UploadRun.retryOf(old);
    _runs[jobId] = run;
    _emit();
    unawaited(_send(run));
  }

  @override
  Future<void> cancel(int jobId) async {
    final run = _runs[jobId];
    if (run == null) return;
    if (run.job.state is UploadJobFailed) return _remove(run);
    // The job leaves when the call ends with a cancel, so the file isn't
    // deleted while dio may still be reading it.
    if (run.job.state is UploadJobUploading) run.token.cancel();
  }

  @override
  Future<void> dismiss(int jobId) async {
    final run = _runs[jobId];
    if (run == null || run.job.state is! UploadJobFailed) return;
    await _remove(run);
  }

  @override
  Future<void> onSignedOut() => _clear();

  @override
  Future<void> onSessionExpired() => _clear();

  // The list as the session knows it; null when it can't be read now.
  Future<DocumentsStatus?> _listed() async =>
      (await _repository.getStatus()).toNullable();

  // Why [type] can't start now, or null when it can.
  UploadStartResult? _refusal(DocumentType type, DocumentsStatus? status) =>
      switch (type) {
        DocumentType.passport when _isRunning(_passportRun) =>
          UploadStartResult.busy,
        DocumentType.attachment
            when attachmentLimitReached(
              status ?? const DocumentsStatus(complete: false),
              _snapshot(),
            ) =>
          UploadStartResult.limitReached,
        _ => null,
      };

  Future<UploadStartResult> _refuse(
    PickedFile file,
    UploadStartResult result,
  ) async {
    // The retry path may hand back the file a job already holds.
    if (_runs.values.every((run) => run.file.path != file.path)) {
      await _discarder.discard(file);
    }
    return result;
  }

  Future<void> _send(UploadRun run) async {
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

  void _onProgress(UploadRun run, UploadProgress progress) {
    if (!_isCurrent(run) || run.job.state is! UploadJobUploading) return;
    final fraction = progress.fraction;
    // From 100% the bar waits for the reply, so it goes back to "no
    // number" (research R7).
    final value = fraction == null || fraction >= 1 ? null : fraction;
    final percent = value == null ? null : (value * 100).floor();
    if (percent == run.percent) return;
    run
      ..percent = percent
      ..job = run.jobIn(const UploadJobUploading(), progress: value);
    _emit();
  }

  Future<void> _onDone(UploadRun run) async {
    run.job = run.jobIn(const UploadJobDone());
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

  // A retry found the file already on the server: the job is uploaded, with
  // no second send. The check's own reload brought the list.
  Future<void> _endAsUploaded(UploadRun run) async {
    run.job = run.jobIn(const UploadJobDone());
    _emit();
    await _remove(run);
  }

  Future<void> _onError(UploadRun run, Object error) async {
    final attempt = uploadAttemptOf(error, _logger, type: run.type);
    switch (attempt) {
      case UploadAttemptCancelled():
        await _remove(run);
      case UploadAttemptFailed(failure: UploadFailure.sessionExpired):
        // The session flow runs on its own; nothing here is worth keeping.
        _logger.warning('${run.type.name} upload ended: session expired');
        await _remove(run);
      case UploadAttemptFailed(:final failure):
        _fail(run, failure);
      case UploadAttemptRefused():
        await _onRefused(run);
      case UploadAttemptDone():
        await _onDone(run);
    }
  }

  // A plain 400. For an attachment it may mean "you hold the most already"
  // (another phone, a race): the list says so, the server's text is never
  // read.
  Future<void> _onRefused(UploadRun run) async {
    if (run.type != DocumentType.attachment) {
      return _fail(run, UploadFailure.server);
    }
    final reloaded = await _repository.getStatus(refresh: true);
    // Cancelled, dismissed or cleared while the list loaded.
    if (!_isCurrent(run)) return;
    final full = reloaded.fold(
      (_) => false,
      (status) => status.attachmentsFull,
    );
    _fail(run, full ? UploadFailure.attachmentLimit : UploadFailure.server);
  }

  void _fail(UploadRun run, UploadFailure failure) {
    _logger.warning('${run.type.name} upload failed: ${failure.name}');
    // The last bar stays, for D.5's partial bar.
    run.job = run.jobIn(UploadJobFailed(failure), progress: run.job.progress);
    _emit();
  }

  Future<void> _remove(UploadRun run) async {
    if (!_isCurrent(run)) return;
    _runs.remove(run.id);
    _emit();
    await _discarder.discard(run.file);
    // The picker's cache holds every picked file, so it goes only when no
    // other job needs its file.
    if (_runs.isEmpty) await _discarder.clearPickerCache();
  }

  Future<void> _clear() async {
    final runs = _runs.values.toList();
    _runs.clear();
    _retrying.clear();
    if (runs.isNotEmpty) _emit();
    for (final run in runs) {
      run.token.cancel();
      await _discarder.discard(run.file);
    }
    await _discarder.clearPickerCache();
  }

  // The passport's job, running or failed; there is at most one.
  UploadRun? get _passportRun => _runs.values
      .where((run) => run.type == DocumentType.passport)
      .firstOrNull;

  // A job that is uploading or done; a failed one is not running.
  bool _isRunning(UploadRun? run) =>
      run != null && run.job.state is! UploadJobFailed;

  // A failed job Retry may send again: not one the limit stopped.
  bool _isRetryable(UploadRun run) => switch (run.job.state) {
    UploadJobFailed(failure: UploadFailure.attachmentLimit) => false,
    UploadJobFailed() => true,
    _ => false,
  };

  bool _isCurrent(UploadRun run) => identical(_runs[run.id], run);

  List<UploadJob> _snapshot() =>
      List.unmodifiable([for (final run in _runs.values) run.job]);

  void _emit() => _changes.add(_snapshot());
}
