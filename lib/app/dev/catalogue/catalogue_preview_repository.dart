import 'dart:async';

import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_samples.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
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

/// How the Catalogue screens' stub catalogue answers (spec 005, T074).
enum PreviewReply {
  /// With the samples.
  ok,

  /// Never: the screen stays on its placeholders.
  loading,

  /// With an empty catalogue: no universities and no fields.
  empty,

  /// With a server error.
  error,
}

/// A [CatalogueRepository] over [CataloguePreviewSamples] that answers as
/// [reply] says, in memory: it sends no request and caches nothing.
///
/// Lookups by an unknown id answer "not found", as the real repository
/// does, so U.10 and P.1's not found open with [reply] ok. [offline] fails
/// every load with a network failure, as a first open with no connection
/// and nothing cached would.
final class PreviewCatalogueRepository implements CatalogueRepository {
  /// Creates the stub.
  PreviewCatalogueRepository(this.reply, {this.offline = false});

  /// How every load answers.
  final PreviewReply reply;

  /// Whether every load fails as offline.
  final bool offline;

  static const Failure _serverError = Failure.server(statusCode: 500);

  // A load that never ends, for the placeholders.
  final Completer<Never> _never = Completer<Never>();

  Future<Either<Failure, T>> _answer<T>(T Function() value, {T? empty}) =>
      switch (reply) {
        _ when offline => Future.value(const Left(Failure.network())),
        PreviewReply.loading => _never.future,
        PreviewReply.error => Future.value(const Left(_serverError)),
        PreviewReply.empty when empty != null => Future.value(Right(empty)),
        _ => Future.value(Right(value())),
      };

  @override
  Future<Either<Failure, ExploreOverview>> getExploreOverview({
    bool refresh = false,
  }) => _answer(
    () => CataloguePreviewSamples.overview,
    empty: CataloguePreviewSamples.emptyOverview,
  );

  @override
  Future<Either<Failure, List<University>>> getUniversities({
    bool refresh = false,
  }) => _answer(
    () => CataloguePreviewSamples.universities,
    empty: const <University>[],
  );

  @override
  Future<Either<Failure, UniversityLookup>> getUniversity(int id) =>
      _answer(() {
        final university = CataloguePreviewSamples.universityById(id);
        return university == null
            ? const UniversityNotFound()
            : UniversityFound(university);
      });

  @override
  Future<Either<Failure, FieldResults?>> getFieldResults(
    int fieldId,
    int? levelId, {
    bool refresh = false,
  }) => _answer(
    () => CataloguePreviewSamples.fields.any((f) => f.id == fieldId)
        ? CataloguePreviewSamples.fieldResults(fieldId, levelId)
        : null,
  );

  @override
  Future<Either<Failure, ProgrammePage>> getUniversityProgrammes(
    int universityId,
    int? levelId,
    int page,
  ) => _answer(() {
    final items = [
      for (final programme in CataloguePreviewSamples.programmes)
        if (programme.university.id == universityId &&
            (levelId == null || programme.level.id == levelId))
          programme,
    ];
    return ProgrammePage(
      items: items,
      page: 1,
      lastPage: 1,
      total: items.length,
    );
  });

  @override
  Future<Either<Failure, ProgrammeLookup>> getProgramme(
    int id, {
    bool refresh = false,
  }) => _answer(() {
    for (final programme in CataloguePreviewSamples.programmes) {
      if (programme.id == id) {
        return ProgrammeFound(
          programme,
          CataloguePreviewSamples.universityById(programme.university.id),
        );
      }
    }
    return const ProgrammeNotFound();
  });

  @override
  Future<Either<Failure, List<Programme>>> searchProgrammes(
    String name,
    int levelId,
  ) => _answer(
    () => [
      for (final programme in CataloguePreviewSamples.programmes)
        if (programme.level.id == levelId &&
            programme.name.toLowerCase().contains(name.trim().toLowerCase()))
          programme,
    ],
    empty: const <Programme>[],
  );

  // The levels and fields always load, so a screen's error or placeholder
  // is its own, not the level sheet's.
  @override
  Future<Either<Failure, List<Level>>> getLevels() =>
      Future.value(const Right(CataloguePreviewSamples.levels));

  @override
  Future<Either<Failure, List<Field>>> getFields() =>
      Future.value(const Right(CataloguePreviewSamples.fields));
}

/// A [ConnectivityService] fixed at [status], for the offline entries.
final class PreviewCatalogueConnectivity implements ConnectivityService {
  /// Creates the service.
  const PreviewCatalogueConnectivity(this.status);

  /// What the device reports.
  final ConnectivityStatus status;

  @override
  Future<ConnectivityStatus> currentStatus() async => status;

  @override
  Stream<ConnectivityStatus> get onStatusChanged =>
      const Stream<ConnectivityStatus>.empty();
}
