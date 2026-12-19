import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';

/// Takes a university out of the selection (spec 006, FR-007); the last
/// one clears it (FR-009).
class RemoveUniversityUseCase {
  /// Creates the use case.
  RemoveUniversityUseCase(this._selection);

  final SelectionRepository _selection;

  /// Removes the university with [universityId].
  void call(int universityId) => _selection.remove(universityId);
}
