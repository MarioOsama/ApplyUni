import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:equatable/equatable.dart';

/// A tick on Pick universities: the row's university and the programme the
/// screen is for.
class ToggleUniversityParams extends Equatable {
  /// Creates a [ToggleUniversityParams].
  const ToggleUniversityParams({
    required this.subject,
    required this.startUniversityId,
    required this.offering,
  });

  /// The programme Pick universities is for.
  final Programme subject;

  /// The university the student started from.
  final int startUniversityId;

  /// The row ticked or unticked.
  final Offering offering;

  @override
  List<Object?> get props => [subject, startUniversityId, offering];
}

/// Ticks or unticks a university on Pick universities (spec 006, US1 #3,
/// #6; FR-004).
///
/// Unticking the last one clears the selection (FR-009). The screen stays
/// open on its programme, so ticking one again starts the selection anew
/// with the same programme and "Your pick".
class ToggleUniversityUseCase {
  /// Creates the use case.
  ToggleUniversityUseCase(this._selection);

  final SelectionRepository _selection;

  /// Ticks or unticks [params]' university.
  ToggleOutcome call(ToggleUniversityParams params) {
    final current = _selection.current;
    if (current == null) {
      _selection.start(
        Selection(
          subject: params.subject,
          startUniversityId: params.startUniversityId,
          universities: [params.offering],
        ),
      );
      return ToggleOutcome.added;
    }
    // The selection moved to another programme while the screen was open
    // (a switch elsewhere): this screen's ticks no longer apply.
    if (current.key != ProgrammeKey.of(params.subject)) {
      return ToggleOutcome.ignored;
    }
    return _selection.toggle(params.offering);
  }
}
