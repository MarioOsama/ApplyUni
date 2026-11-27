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
/// sent.
final class DocumentsPreviewUploads implements DocumentUploads {
  /// Creates the store with [seed] as its jobs.
  DocumentsPreviewUploads(Map<DocumentType, UploadJob> seed)
    : _jobs = Map.of(seed);

  /// The progress an uploading row shows: a sweeping bar would never settle
  /// in a test, and a fixed one is easy to read.
  static const double uploadingProgress = 0.62;

  /// A seeded upload of [type] in progress.
  static UploadJob uploading(DocumentType type, String name) => UploadJob(
    type: type,
    fileName: name,
    progress: uploadingProgress,
    state: const UploadJobUploading(),
  );

  /// A seeded upload of [type] being prepared, with no progress yet.
  static UploadJob preparing(DocumentType type, String name) => UploadJob(
    type: type,
    fileName: name,
    state: const UploadJobPreparing(),
  );

  /// A seeded upload of [type] that failed for [failure].
  static UploadJob failed(
    DocumentType type,
    String name,
    UploadFailure failure,
  ) => UploadJob(
    type: type,
    fileName: name,
    progress: 0.4,
    state: UploadJobFailed(failure),
  );

  final Map<DocumentType, UploadJob> _jobs;
  final StreamController<Map<DocumentType, UploadJob>> _changes =
      StreamController<Map<DocumentType, UploadJob>>.broadcast();

  /// Ends the stream; call it when the entry is left.
  Future<void> close() => _changes.close();

  void _emit() {
    if (!_changes.isClosed) _changes.add(Map.unmodifiable(_jobs));
  }

  // The current map first, then each change, as the real store does.
  @override
  Stream<Map<DocumentType, UploadJob>> get jobs async* {
    yield Map.unmodifiable(_jobs);
    yield* _changes.stream;
  }

  @override
  Future<UploadStartResult> start(DocumentType type, PickedFile file) async {
    final running = _jobs[type];
    if (running != null && running.state is! UploadJobFailed) {
      return UploadStartResult.busy;
    }
    _jobs[type] = uploading(type, file.name);
    _emit();
    return UploadStartResult.started;
  }

  @override
  Future<void> retry(DocumentType type) async {
    final job = _jobs[type];
    if (job == null || job.state is! UploadJobFailed) return;
    _jobs[type] = uploading(type, job.fileName);
    _emit();
  }

  @override
  Future<void> cancel(DocumentType type) async {
    if (_jobs.remove(type) != null) _emit();
  }

  @override
  Future<void> dismiss(DocumentType type) async {
    if (_jobs[type]?.state is UploadJobFailed) {
      _jobs.remove(type);
      _emit();
    }
  }
}
