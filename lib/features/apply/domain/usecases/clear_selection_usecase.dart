import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';

/// Drops the selection and its form draft (spec 006, FR-009).
class ClearSelectionUseCase {
  /// Creates the use case.
  ClearSelectionUseCase(this._selection);

  final SelectionRepository _selection;

  /// Clears the selection.
  void call() => _selection.clear();
}
