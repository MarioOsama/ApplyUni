import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';

/// Watches the uploads in progress, by slot (spec 007, data-model §2.4).
///
/// Each value is every job the student has right now, at most one per
/// [DocumentType]; a finished or dismissed job leaves the map.
///
/// Until T041 this is a stub, so My documents can already be built around
/// the uploads: it reads no store and emits an empty map once.
class WatchUploadsUseCase
    implements StreamUseCase<Map<DocumentType, UploadJob>, NoParams> {
  /// Creates the use case.
  const WatchUploadsUseCase();

  // TODO(T041): read the `DocumentUploads` contract's stream, which also
  // emits on every progress step, failure and cancel.
  @override
  Stream<Map<DocumentType, UploadJob>> call(NoParams params) =>
      Stream.value(const <DocumentType, UploadJob>{});
}
