import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';

/// Puts freshly found offerings into the selection (spec 006, FR-003a).
///
/// Apply on P.1 picks the record the student opened, with the details P.1
/// had. Once Pick universities has found every university's row, each picked
/// university takes its row's record (the first with a fee) and the list's
/// logo and country, so the application names the record FR-003a chose.
class RefreshSelectionUseCase {
  /// Creates the use case.
  RefreshSelectionUseCase(this._selection);

  final SelectionRepository _selection;

  /// Swaps each picked university's offering for its entry in [found],
  /// which lists the offerings of the selection's programme.
  void call(List<Offering> found) {
    final current = _selection.current;
    if (current == null) return;
    final byId = {
      for (final o in found)
        if (ProgrammeKey.of(o.programme) == current.key) o.universityId: o,
    };
    final refreshed = [
      for (final o in current.universities) byId[o.universityId] ?? o,
    ];
    final next = current.withUniversities(refreshed);
    if (next != current) _selection.replace(next);
  }
}
