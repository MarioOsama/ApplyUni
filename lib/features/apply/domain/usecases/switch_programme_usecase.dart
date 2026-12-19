import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/entities/switch_preview.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';

/// "Switch programme" on AP.2 (spec 006 US3 #2, FR-008): the selection
/// becomes [SwitchPreview.newSubject] at the kept universities, plus the
/// one it was opened at when the preview made room for it.
///
/// The university it was opened at becomes the start ("Your pick"). The
/// form draft stays: the student's name and phone don't depend on the
/// programme.
class SwitchProgrammeUseCase {
  /// Creates the use case.
  SwitchProgrammeUseCase(this._selection);

  final SelectionRepository _selection;

  /// Switches as [preview] says, and returns how many universities were
  /// removed.
  int call(SwitchPreview preview) {
    final added = preview.added;
    final universities = [...preview.kept, ?added];
    // Never empty: with nothing kept there is room, so the preview adds
    // the university the programme was opened at.
    if (universities.isEmpty) return preview.removed.length;
    _selection.replace(
      Selection(
        subject: preview.newSubject,
        startUniversityId: preview.newSubject.university.id,
        universities: universities,
      ),
    );
    return preview.removed.length;
  }
}
