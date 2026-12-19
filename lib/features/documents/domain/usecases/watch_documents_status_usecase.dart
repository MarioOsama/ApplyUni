import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';

/// Watches the student's documents status (spec 007, research R12).
///
/// Emits the status after every successful reload: an upload that finished,
/// a delete, a pull to refresh. The Profile row listens so its summary
/// follows what My documents does, without asking the server again.
class WatchDocumentsStatusUseCase
    implements StreamUseCase<DocumentsStatus, NoParams> {
  /// Creates the use case.
  const WatchDocumentsStatusUseCase(this._repository);

  final DocumentsRepository _repository;

  /// The repository's broadcast stream: each listener sees only the
  /// changes that come after it subscribes, so it never replays an old
  /// status (that is what `GetDocumentsStatusUseCase` is for).
  @override
  Stream<DocumentsStatus> call(NoParams params) => _repository.statusChanges;
}
