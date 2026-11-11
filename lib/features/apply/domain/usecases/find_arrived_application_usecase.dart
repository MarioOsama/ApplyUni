import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_past_applications_usecase.dart';

/// The lost-reply check (spec 006, FR-018; research R8): after a timeout or
/// a dropped connection, did the send reach the server after all?
///
/// True only when a record the duplicate check did not see (its id is not
/// in the baseline) has the selection's programme name and covers every
/// selected university. An older record, such as one the student chose to
/// "send anyway" over, never counts. Any failure answers false, and the
/// app sends again.
class FindArrivedApplicationUseCase {
  /// Creates the use case.
  const FindArrivedApplicationUseCase(this._getPast);

  final GetPastApplicationsUseCase _getPast;

  /// Reads the list again and looks for [selection]'s application among
  /// the records not in [seenRecordIds].
  Future<bool> call(Selection selection, Set<String> seenRecordIds) async {
    try {
      final past = (await _getPast(const NoParams())).toNullable();
      if (past == null) return false;
      final selected = {for (final o in selection.universities) o.universityId};
      return past.any((record) {
        final name = record.programmeName;
        return !seenRecordIds.contains(record.id) &&
            name != null &&
            ProgrammeKey.normalise(name) == selection.key.normalisedName &&
            selected.every(record.universityIds.contains);
      });
    } on Object {
      return false;
    }
  }
}
