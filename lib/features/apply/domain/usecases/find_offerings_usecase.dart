import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// Which programme to find the universities for, and which university the
/// student started from.
class FindOfferingsParams extends Equatable {
  /// Creates a [FindOfferingsParams].
  const FindOfferingsParams({
    required this.subject,
    required this.startUniversityId,
  });

  /// The selection's programme.
  final Programme subject;

  /// The university listed first ("Your pick").
  final int startUniversityId;

  @override
  List<Object?> get props => [subject, startUniversityId];
}

/// Finds every university offering the subject: the rows of Pick
/// universities (AP.3; spec 006, research R6, FR-002 – FR-003a).
///
/// 1. The catalogue's name search at the subject's level is a substring
///    match, so only records with the subject's exact [ProgrammeKey] stay.
/// 2. One row per university: its first record in catalogue order that has
///    a fee, else its first record (FR-003a).
/// 3. The start university first, then the universities list's order, then
///    universities the list doesn't have, by name.
///
/// It keeps its last result per key for the session, so AP.3 can show it
/// again at once, offline too ([cached]; research R15). Register it once.
class FindOfferingsUseCase
    implements UseCase<List<Offering>, FindOfferingsParams> {
  /// Creates the use case over the catalogue.
  FindOfferingsUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  // Ordered by the universities list; the start goes first on reading.
  final Map<ProgrammeKey, List<Offering>> _found = {};

  /// What the last successful call found for [params]'s programme, in
  /// [params]' order, or null when nothing was found yet this session.
  List<Offering>? cached(FindOfferingsParams params) {
    final found = _found[ProgrammeKey.of(params.subject)];
    return found == null ? null : _startFirst(found, params);
  }

  @override
  Future<Either<Failure, List<Offering>>> call(
    FindOfferingsParams params,
  ) async {
    final subject = params.subject;
    final results = await Future.wait([
      _catalogue.searchProgrammes(subject.name, subject.level.id),
      _catalogue.getUniversities(),
    ]);
    final programmes = results[0] as Either<Failure, List<Programme>>;
    final universities = results[1] as Either<Failure, List<University>>;
    return programmes.flatMap(
      (programmes) => universities.map((universities) {
        final found = _offerings(subject, programmes, universities);
        _found[ProgrammeKey.of(subject)] = found;
        return _startFirst(found, params);
      }),
    );
  }

  static List<Offering> _offerings(
    Programme subject,
    List<Programme> programmes,
    List<University> universities,
  ) {
    final key = ProgrammeKey.of(subject);
    // Per university, its records of the programme in catalogue order.
    final records = <int, List<Programme>>{};
    for (final programme in programmes) {
      if (ProgrammeKey.of(programme) != key) continue;
      (records[programme.university.id] ??= []).add(programme);
    }
    // The subject is always offered by its own university, even if the
    // search missed it.
    records.putIfAbsent(subject.university.id, () => [subject]);

    final listed = {for (final u in universities) u.id: u};
    final order = {
      for (final (i, u) in universities.indexed) u.id: i,
    };
    final offerings =
        [
          for (final entry in records.entries)
            Offering.of(
              entry.value.firstWhere(
                (p) => p.fee != null,
                orElse: () => entry.value.first,
              ),
              listed[entry.key],
            ),
        ]..sort((a, b) {
          final ia = order[a.universityId];
          final ib = order[b.universityId];
          if (ia != null && ib != null) return ia.compareTo(ib);
          if (ia != null) return -1;
          if (ib != null) return 1;
          return a.universityName.compareTo(b.universityName);
        });
    return List.unmodifiable(offerings);
  }

  static List<Offering> _startFirst(
    List<Offering> found,
    FindOfferingsParams params,
  ) => [
    ...found.where((o) => o.universityId == params.startUniversityId),
    ...found.where((o) => o.universityId != params.startUniversityId),
  ];
}
