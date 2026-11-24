import 'dart:async';

import 'package:apply_uni_app/app/dev/apply/apply_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_samples.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_samples.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:fpdart/fpdart.dart';

/// A [CatalogueRepository] over [ApplyPreviewSamples], in memory: it sends
/// no request and caches nothing (spec 006, T079).
///
/// [offerings] decides how the two reads Pick universities makes answer
/// (the search for a programme's universities, and the universities
/// list); every other read always succeeds, so P.1 and U.7 open whatever
/// the entry tests. [dropped] universities are missing from the list, as
/// FR-034 has them when the send's check reads the list afresh. With
/// [programmeGone], the selection's own programme is gone too.
final class ApplyPreviewCatalogue implements CatalogueRepository {
  /// Creates the stub.
  ApplyPreviewCatalogue({
    this.offerings = ApplyPreviewOfferings.ok,
    this.dropped = const {},
    this.programmeGone = false,
  });

  /// How the search for offerings answers.
  final ApplyPreviewOfferings offerings;

  /// The ids of the universities the list no longer has.
  final Set<int> dropped;

  /// Whether the selection's programme is no longer in the catalogue: its
  /// lookup answers "not found" (FR-034).
  final bool programmeGone;

  // A load that never ends, for the placeholders.
  final Completer<Never> _never = Completer<Never>();

  // The dropped universities are only missing from a list read afresh, as
  // the send's check does: Review opened with them listed, and they went
  // while the application was being filled in.
  List<University> _listed({required bool refresh}) => [
    for (final university in ApplyPreviewSamples.universities)
      if (!refresh || !dropped.contains(university.id)) university,
  ];

  Future<Either<Failure, T>> _search<T>(T Function() value) =>
      switch (offerings) {
        ApplyPreviewOfferings.loading => _never.future,
        ApplyPreviewOfferings.error => Future.value(
          const Left(Failure.server(statusCode: 500)),
        ),
        ApplyPreviewOfferings.ok => Future.value(Right(value())),
      };

  @override
  Future<Either<Failure, ExploreOverview>> getExploreOverview({
    bool refresh = false,
  }) async => Right(
    ExploreOverview(
      universities: _listed(refresh: refresh),
      levels: CataloguePreviewSamples.levels,
      fields: CataloguePreviewSamples.fields,
      totalProgrammes: ApplyPreviewSamples.programmes.length,
      programmesPerLevel: const {5: 9, 6: 1},
    ),
  );

  @override
  Future<Either<Failure, List<University>>> getUniversities({
    bool refresh = false,
  }) => _search(() => _listed(refresh: refresh));

  @override
  Future<Either<Failure, UniversityLookup>> getUniversity(int id) async {
    final university = ApplyPreviewSamples.universityById(id);
    return Right(
      university == null
          ? const UniversityNotFound()
          : UniversityFound(university),
    );
  }

  @override
  Future<Either<Failure, FieldResults?>> getFieldResults(
    int fieldId,
    int? levelId, {
    bool refresh = false,
  }) async => const Right(null);

  @override
  Future<Either<Failure, ProgrammePage>> getUniversityProgrammes(
    int universityId,
    int? levelId,
    int page,
  ) async {
    final items = [
      for (final programme in ApplyPreviewSamples.programmes)
        if (programme.university.id == universityId &&
            (levelId == null || programme.level.id == levelId))
          programme,
    ];
    return Right(
      ProgrammePage(items: items, page: 1, lastPage: 1, total: items.length),
    );
  }

  @override
  Future<Either<Failure, ProgrammeLookup>> getProgramme(
    int id, {
    bool refresh = false,
  }) async {
    final programme = ApplyPreviewSamples.programmeById(id);
    return Right(
      programme == null ||
              (programmeGone && id == ApplyPreviewSamples.selectedProgrammeId)
          ? const ProgrammeNotFound()
          : ProgrammeFound(
              programme,
              ApplyPreviewSamples.universityById(programme.university.id),
            ),
    );
  }

  @override
  Future<Either<Failure, List<Programme>>> searchProgrammes(
    String name,
    int levelId,
  ) => _search(
    () => [
      for (final programme in ApplyPreviewSamples.programmes)
        if (programme.level.id == levelId &&
            programme.name.toLowerCase().contains(name.trim().toLowerCase()))
          programme,
    ],
  );

  @override
  Future<Either<Failure, List<Level>>> getLevels() async =>
      const Right(CataloguePreviewSamples.levels);

  @override
  Future<Either<Failure, List<Field>>> getFields() async =>
      const Right(CataloguePreviewSamples.fields);
}
