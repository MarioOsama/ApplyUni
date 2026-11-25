import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/applications/domain/repositories/applications_repository.dart';

/// Tells the applications list when the student's applications changed
/// (after a send), so it can reload (spec 007, contracts routing-and-slots
/// §3).
class WatchApplicationsChangesUseCase implements StreamUseCase<void, NoParams> {
  /// Creates the use case.
  const WatchApplicationsChangesUseCase(this._repository);

  final ApplicationsRepository _repository;

  @override
  Stream<void> call(NoParams params) => _repository.changes;
}
