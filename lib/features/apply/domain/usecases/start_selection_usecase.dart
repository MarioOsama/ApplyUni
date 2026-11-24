import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';

/// What Apply on a programme did to the selection (spec 006, US1, US3).
enum StartOutcome {
  /// There was no selection: it now holds the programme at its university.
  started,

  /// Same programme: its university was added.
  added,

  /// Same programme, and its university is already picked: nothing changed.
  alreadyIn,

  /// Same programme, but 5 universities are picked: nothing changed
  /// (US1 #5; AP.3 opens with AP.4's note).
  limitReached,

  /// Another programme is selected: nothing changed; the student is asked
  /// first (AP.2, US3).
  differentProgramme,
}

/// Apply on a programme's details: starts the selection with that programme
/// and its university, or adds the university to a selection of the same
/// programme (spec 006, FR-001, US1 #1 and #5).
///
/// It never fails. The university's logo and country come from the
/// universities list, which P.1 has already loaded; when the list can't be
/// read the university goes in with its name only, and Pick universities
/// puts the list's details in once it loads.
class StartSelectionUseCase {
  /// Creates the use case.
  StartSelectionUseCase(this._selection, this._catalogue);

  final SelectionRepository _selection;
  final CatalogueRepository _catalogue;

  /// Applies to [programme] at its university.
  Future<StartOutcome> call(Programme programme) async {
    final current = _selection.current;
    final universityId = programme.university.id;
    if (current != null) {
      if (current.key != ProgrammeKey.of(programme)) {
        return StartOutcome.differentProgramme;
      }
      if (current.contains(universityId)) return StartOutcome.alreadyIn;
      if (current.isFull) return StartOutcome.limitReached;
    }

    final offering = Offering.of(programme, await _listed(universityId));
    // Read again: the selection may have changed during the lookup.
    final now = _selection.current;
    if (now == null) {
      _selection.start(
        Selection(
          subject: programme,
          startUniversityId: universityId,
          universities: [offering],
        ),
      );
      return StartOutcome.started;
    }
    if (now.key != ProgrammeKey.of(programme)) {
      return StartOutcome.differentProgramme;
    }
    if (now.contains(universityId)) return StartOutcome.alreadyIn;
    if (now.isFull) return StartOutcome.limitReached;
    _selection.replace(now.withUniversities([...now.universities, offering]));
    return StartOutcome.added;
  }

  Future<University?> _listed(int universityId) async {
    final lookup = await _catalogue.getUniversity(universityId);
    return lookup.fold(
      (_) => null,
      (found) => switch (found) {
        UniversityFound(:final university) => university,
        UniversityNotFound() => null,
      },
    );
  }
}
