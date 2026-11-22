import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_past_applications_usecase.dart';

/// The lost-reply check (spec 006, FR-018; research R8, R16): after a
/// timeout or a dropped connection, did the send reach the server after
/// all?
///
/// True only when an application the duplicate check did not see (its id is
/// not in the baseline) has, for every selected university, an item with
/// that university and the selection's programme name. An older
/// application (the student chose "send anyway") never counts. Any failure
/// answers false, and the app sends again.
class FindArrivedApplicationUseCase {
  /// Creates the use case.
  const FindArrivedApplicationUseCase(this._getPast);

  final GetPastApplicationsUseCase _getPast;

  /// Reads the list again and looks for [selection]'s application among
  /// the ones not in [seenRecordIds].
  Future<bool> call(Selection selection, Set<int> seenRecordIds) async {
    try {
      final past = (await _getPast(const NoParams())).toNullable();
      if (past == null) return false;
      final selected = [for (final o in selection.universities) o.universityId];
      final name = selection.key.normalisedName;
      return past.any((application) {
        if (seenRecordIds.contains(application.id)) return false;
        final covered = {
          for (final item in application.items)
            if (item.programmeName case final String itemName
                when ProgrammeKey.normalise(itemName) == name)
              item.universityId,
        };
        return selected.every(covered.contains);
      });
    } on Object {
      return false;
    }
  }
}
