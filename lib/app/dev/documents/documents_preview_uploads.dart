import 'dart:async';

import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';

/// An in-memory [DocumentUploads] for the My documents screens (spec 007,
/// T066): it starts with the [jobs] an entry seeds and keeps them as the
/// real store does for the buttons an upload row has. Cancel and Close
/// remove the row; Retry puts a failed row back to uploading; a file picked
/// during the entry starts uploading and stays there at 62 %. Nothing is
/// sent. A type's seed may hold several jobs: attachments upload together.
final class DocumentsPreviewUploads implements DocumentUploads {
  /// Creates the store with [seed] as its jobs, each with its own id.
  DocumentsPreviewUploads(List<UploadJob> seed)
    : _jobs = {for (final job in seed) job.id: job},
      _lastId = seed.fold(0, (last, job) => job.id > last ? job.id : last);

  /// The progress an uploading row shows: a sweeping bar would never settle
  /// in a test, and a fixed one is easy to read.
  static const double uploadingProgress = 0.62;

  /// A seeded upload of [type] in progress, with the job id [id].
  static UploadJob uploading(DocumentType type, String name, {int? id}) =>
      UploadJob(
        id: id ?? type.index + 1,
        type: type,
        fileName: name,
        progress: uploadingProgress,
        state: const UploadJobUploading(),
      );

  /// A seeded upload of [type] being prepared, with no progress yet.
  static UploadJob preparing(DocumentType type, String name, {int? id}) =>
      UploadJob(
        id: id ?? type.index + 1,
        type: type,
        fileName: name,
        state: const UploadJobPreparing(),
      );

  /// A seeded upload of [type] that failed for [failure].
  static UploadJob failed(
    DocumentType type,
    String name,
    UploadFailure failure, {
    int? id,
  }) => UploadJob(
    id: id ?? type.index + 1,
    type: type,
    fileName: name,
    progress: 0.4,
    state: UploadJobFailed(failure),
  );

  // By job id, oldest first.
  final Map<int, UploadJob> _jobs;
  final StreamController<List<UploadJob>> _changes =
      StreamController<List<UploadJob>>.broadcast();

  // Picked files take the ids after the seeds'.
  int _lastId;

  /// Ends the stream; call it when the entry is left.
  Future<void> close() => _changes.close();

  List<UploadJob> _snapshot() => List.unmodifiable(_jobs.values);

  void _emit() {
    if (!_changes.isClosed) _changes.add(_snapshot());
  }

  @override
  List<UploadJob> get currentJobs => _snapshot();

  // The current list first, then each change, as the real store does.
  @override
  Stream<List<UploadJob>> get jobs async* {
    yield _snapshot();
    yield* _changes.stream;
  }

  @override
  Future<UploadStartResult> start(DocumentType type, PickedFile file) async {
    // The passport is one file: a running job refuses a second, a failed one
    // is replaced. An attachment adds a file, so it is never busy.
    final passport = _jobs.values
        .where((job) => job.type == DocumentType.passport)
        .firstOrNull;
    if (type == DocumentType.passport) {
      if (passport != null && passport.state is! UploadJobFailed) {
        return UploadStartResult.busy;
      }
      if (passport != null) _jobs.remove(passport.id);
    }
    final id = ++_lastId;
    _jobs[id] = _withId(uploading(type, file.name), id);
    _emit();
    return UploadStartResult.started;
  }

  @override
  Future<void> retry(int jobId) async {
    final job = _jobs[jobId];
    if (job == null || job.state is! UploadJobFailed) return;
    _jobs[jobId] = _withId(uploading(job.type, job.fileName), jobId);
    _emit();
  }

  @override
  Future<void> cancel(int jobId) async {
    if (_jobs.remove(jobId) != null) _emit();
  }

  @override
  Future<void> dismiss(int jobId) async {
    if (_jobs[jobId]?.state is UploadJobFailed) {
      _jobs.remove(jobId);
      _emit();
    }
  }

  static UploadJob _withId(UploadJob job, int id) => UploadJob(
    id: id,
    type: job.type,
    fileName: job.fileName,
    progress: job.progress,
    state: job.state,
  );
}
