import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/entities/switch_preview.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:fpdart/fpdart.dart';

/// What switching the selection to another programme would do, for the
/// "Switch programme?" sheet (AP.2; spec 006 US3, FR-008, data-model §2.2).
///
/// It finds the universities offering the new programme the way Pick
/// universities does, then sorts the picked ones:
///
/// - kept: those that offer it too, in the order picked, each with its own
///   record of the new programme (the one Pick universities would show);
/// - removed: the others;
/// - added: the university the new programme was opened at, when it isn't
///   kept already and there is room beside the kept ones.
///
/// When the search fails it uses what was found for the programme earlier
/// this session, if anything; with nothing found it fails, and nothing
/// changes. Right(null) means there is nothing to switch from: no
/// selection, or one of the same programme already.
class PreviewSwitchUseCase {
  /// Creates the use case.
  PreviewSwitchUseCase(this._selection, this._findOfferings);

  final SelectionRepository _selection;
  final FindOfferingsUseCase _findOfferings;

  /// Previews switching to [programme].
  Future<Either<Failure, SwitchPreview?>> call(Programme programme) async {
    if (!_differs(programme)) return const Right(null);
    final params = FindOfferingsParams(
      subject: programme,
      startUniversityId: programme.university.id,
    );
    final found = await _findOfferings(params);
    final offerings = found.fold(
      (failure) => _findOfferings.cached(params),
      (offerings) => offerings,
    );
    // Null only when the search failed: pass its failure on.
    if (offerings == null) return found.map((_) => null);
    // Read again: the selection may have changed during the search.
    final current = _selection.current;
    if (current == null || !_differs(programme)) return const Right(null);
    return Right(_preview(programme, current, offerings));
  }

  bool _differs(Programme programme) {
    final current = _selection.current;
    return current != null && current.key != ProgrammeKey.of(programme);
  }

  static SwitchPreview _preview(
    Programme programme,
    Selection current,
    List<Offering> offerings,
  ) {
    final byId = {for (final o in offerings) o.universityId: o};
    final kept = <Offering>[];
    final removed = <Offering>[];
    for (final picked in current.universities) {
      final offering = byId[picked.universityId];
      if (offering == null) {
        removed.add(picked);
      } else {
        kept.add(offering);
      }
    }
    final openedAt = programme.university.id;
    final keptOpenedAt = kept.any((o) => o.universityId == openedAt);
    final added = keptOpenedAt || kept.length >= Selection.max
        ? null
        // The search always lists the university the programme was opened
        // at; P.1's own record stands in should it ever not.
        : byId[openedAt] ?? Offering.of(programme, null);
    return SwitchPreview(
      newSubject: programme,
      kept: List.unmodifiable(kept),
      removed: List.unmodifiable(removed),
      added: added,
    );
  }
}
