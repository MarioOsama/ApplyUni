import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_past_applications_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';

/// Finds the universities the student already applied to for the
/// selection's programme (spec 006, FR-017; research R8, R16).
///
/// The check is per item: an item of a past application counts when its
/// programme name matches the selection's (case and spacing ignored) and,
/// when the catalogue answers for the item's programme id, its level
/// matches too (the name alone decides when the lookup fails or finds
/// nothing). Its university is then "already applied". The selection's
/// universities are not used to filter: the student can add universities
/// from Review afterwards, so the caller intersects the result with the
/// current selection. Every application's id goes into
/// [DuplicateCheck.seenRecordIds], the baseline for the lost-reply check.
///
/// It never throws and never blocks Review: a failure, or more than
/// [timeLimit], answers [DuplicateCheck.unchecked] and Review shows no
/// warnings.
class CheckDuplicatesUseCase {
  /// Creates the use case.
  const CheckDuplicatesUseCase(this._getPast, this._catalogue);

  /// How long the check may take before Review goes on without it.
  static const Duration timeLimit = Duration(seconds: 5);

  final GetPastApplicationsUseCase _getPast;
  final CatalogueRepository _catalogue;

  /// Checks [selection] against the student's past applications.
  Future<DuplicateCheck> call(Selection selection) async {
    try {
      return await _check(selection).timeout(timeLimit);
    } on Object {
      // Timeout or a bug: a missing warning is better than a stuck screen.
      return DuplicateCheck.unchecked;
    }
  }

  Future<DuplicateCheck> _check(Selection selection) async {
    final past = (await _getPast(const NoParams())).toNullable();
    if (past == null) return DuplicateCheck.unchecked;

    final candidates = [
      for (final application in past)
        for (final item in application.items)
          if (_isSameProgramme(item, selection)) item,
    ];
    final levels = await _levelsOf(candidates);

    final applied = <int>{};
    for (final item in candidates) {
      final level = levels[item.programmeId];
      if (level != null && level != selection.key.levelId) continue;
      applied.add(item.universityId);
    }
    return DuplicateCheck(
      alreadyApplied: applied,
      checked: true,
      seenRecordIds: {for (final application in past) application.id},
    );
  }

  // The catalogue level of each distinct programme id, looked up once. An
  // id the catalogue can't answer for is missing from the map.
  Future<Map<int, int>> _levelsOf(List<PastApplicationItem> items) async {
    final ids = {for (final item in items) item.programmeId}.toList();
    final found = await Future.wait([for (final id in ids) _levelOf(id)]);
    return {
      for (final (index, id) in ids.indexed) id: ?found[index],
    };
  }

  Future<int?> _levelOf(int id) async {
    try {
      final lookup = (await _catalogue.getProgramme(id)).toNullable();
      return lookup is ProgrammeFound ? lookup.programme.level.id : null;
    } on Object {
      return null;
    }
  }

  static bool _isSameProgramme(PastApplicationItem item, Selection selection) {
    final name = item.programmeName;
    return name != null &&
        ProgrammeKey.normalise(name) == selection.key.normalisedName;
  }
}
