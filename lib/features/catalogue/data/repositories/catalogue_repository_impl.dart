import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/bounded_pool.dart';
import 'package:apply_uni_app/features/catalogue/data/catalogue_memory_cache.dart';
import 'package:apply_uni_app/features/catalogue/data/datasources/catalogue_remote_data_source.dart';
import 'package:apply_uni_app/features/catalogue/data/repositories/field_results_loader.dart';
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
import 'package:apply_uni_app/features/catalogue/domain/services/field_grouping.dart';
import 'package:apply_uni_app/features/catalogue/domain/services/level_ordering.dart';
import 'package:fpdart/fpdart.dart';

/// The [CatalogueRepository] over the catalogue endpoints (spec 005,
/// data-model §2, contracts/catalogue-api.md §3).
///
/// Every request goes through one [BoundedPool] (4 at a time, R6). The
/// universities list, levels, fields, totals, field results and programmes
/// are kept in the [CatalogueMemoryCache] (R3); programme pages aren't.
class CatalogueRepositoryImpl implements CatalogueRepository {
  /// Creates the repository.
  CatalogueRepositoryImpl({
    required CatalogueRemoteDataSource dataSource,
    required BoundedPool pool,
    required CatalogueMemoryCache cache,
  }) : _dataSource = dataSource,
       _pool = pool,
       _cache = cache,
       _fieldLoader = FieldResultsLoader(dataSource, pool);

  final CatalogueRemoteDataSource _dataSource;
  final BoundedPool _pool;
  final CatalogueMemoryCache _cache;
  final FieldResultsLoader _fieldLoader;

  @override
  Future<Either<Failure, ExploreOverview>> getExploreOverview({
    bool refresh = false,
  }) => _guard(() async {
    // Universities first: Explore shows them before anything else (R4).
    final universities = _universities(refresh: refresh);
    final fields = _fields(refresh: refresh);
    final total = _total(refresh: refresh);
    final levels = _levels(refresh: refresh).then(
      (levels) async => (
        levels: levels,
        totals: await Future.wait([
          for (final level in levels) _levelTotal(level.id, refresh: refresh),
        ], eagerError: true),
      ),
    );
    // Future.wait listens to every future, so a second failure is handled.
    await Future.wait<Object?>([
      universities,
      fields,
      total,
      levels,
    ], eagerError: true);

    final loadedLevels = await levels;
    final perLevel = {
      for (final (index, level) in loadedLevels.levels.indexed)
        level.id: loadedLevels.totals[index],
    };
    return ExploreOverview(
      universities: await universities,
      levels: LevelOrdering.visible(loadedLevels.levels, perLevel),
      fields: await fields,
      totalProgrammes: await total,
      programmesPerLevel: perLevel,
    );
  });

  @override
  Future<Either<Failure, List<University>>> getUniversities({
    bool refresh = false,
  }) => _guard(() => _universities(refresh: refresh));

  @override
  Future<Either<Failure, UniversityLookup>> getUniversity(int id) =>
      _guard(() async {
        final university = _listed(await _universities(), id);
        return university == null
            ? const UniversityNotFound()
            : UniversityFound(university);
      });

  @override
  Future<Either<Failure, FieldResults?>> getFieldResults(
    int fieldId,
    int? levelId, {
    bool refresh = false,
  }) => _guard(() async {
    final field = _fieldById(await _fields(), fieldId);
    if (field == null) return null;
    return _cache.getOrLoad(
      ('field', field.id, levelId),
      () async => _fieldLoader.load(field, levelId, await _universities()),
      refresh: refresh,
    );
  });

  @override
  Future<Either<Failure, ProgrammePage>> getUniversityProgrammes(
    int universityId,
    int? levelId,
    int page,
  ) => _guard(() async {
    final model = await _pool.run(
      () => _dataSource.getProgrammes(
        universityId: universityId,
        degreeId: levelId,
        page: page,
      ),
    );
    return model.toEntity();
  });

  @override
  Future<Either<Failure, ProgrammeLookup>> getProgramme(
    int id, {
    bool refresh = false,
  }) async {
    try {
      final programme = _programme(id, refresh: refresh);
      final universities = _universities();
      await Future.wait<Object?>([programme, universities], eagerError: true);
      final found = await programme;
      return Right(
        ProgrammeFound(found, _listed(await universities, found.university.id)),
      );
    } on ServerException catch (e) {
      // `programs/{id}` answers 400 for an id it doesn't have, and a
      // numeric id has nothing else to reject (R10). A problem-details 400
      // is a ValidationException, so it can't land here.
      if (e.statusCode == 400) return const Right(ProgrammeNotFound());
      return Left(mapExceptionToFailure(e));
    } on Object catch (e) {
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, List<Programme>>> searchProgrammes(
    String name,
    int levelId,
  ) => _guard(() {
    final query = name.trim();
    return _cache.getOrLoad(
      // Case ignored, as the server ignores it. Inner spaces are kept: the
      // server reads them literally, so "a  b" can find other programmes
      // than "a b" (research R6).
      ('search', query.toLowerCase(), levelId),
      () => _searchAllPages(query, levelId),
    );
  });

  @override
  Future<Either<Failure, List<Level>>> getLevels() => _guard(_levels);

  @override
  Future<Either<Failure, List<Field>>> getFields() => _guard(_fields);

  // ---- Cached loads. Each request goes through the pool. ----

  Future<List<University>> _universities({bool refresh = false}) =>
      _cache.getOrLoad('universities', () async {
        final models = await _pool.run(_dataSource.getUniversities);
        return [for (final model in models) model.toEntity()];
      }, refresh: refresh);

  Future<List<Field>> _fields({bool refresh = false}) =>
      _cache.getOrLoad('fields', () async {
        final models = await _pool.run(_dataSource.getDepartments);
        return FieldGrouping.group([
          for (final model in models) model.toEntity(),
        ]);
      }, refresh: refresh);

  Future<List<Level>> _levels({bool refresh = false}) =>
      _cache.getOrLoad('levels', () async {
        final models = await _pool.run(_dataSource.getDegrees);
        return LevelOrdering.ordered([
          for (final model in models) model.toEntity(),
        ]);
      }, refresh: refresh);

  Future<int> _total({bool refresh = false}) => _cache.getOrLoad(
    'total',
    () async => (await _pool.run(_dataSource.getProgrammes)).total,
    refresh: refresh,
  );

  Future<int> _levelTotal(int levelId, {bool refresh = false}) =>
      _cache.getOrLoad(
        ('levelTotal', levelId),
        () async => (await _pool.run(
          () => _dataSource.getProgrammes(degreeId: levelId),
        )).total,
        refresh: refresh,
      );

  Future<Programme> _programme(int id, {bool refresh = false}) =>
      _cache.getOrLoad(('programme', id), () async {
        final model = await _pool.run(() => _dataSource.getProgramme(id));
        return model.toEntity();
      }, refresh: refresh);

  // Page 1 gives lastPage; the other pages go through the pool once it has
  // arrived, chained outside page 1's job so a pool of 1 can't deadlock (as
  // in FieldResultsLoader). Any failing page fails the whole search: a
  // partial list would hide universities that offer the programme.
  Future<List<Programme>> _searchAllPages(String query, int levelId) async {
    Future<ProgrammePage> page(int number) async =>
        (await _dataSource.getProgrammes(
          query: query,
          degreeId: levelId,
          page: number,
        )).toEntity();

    final first = await _pool.run(() => page(1));
    final rest = await _pool.runAll([
      for (var number = 2; number <= first.lastPage; number++)
        () => page(number),
    ]);
    return [
      ...first.items,
      for (final page in rest) ...page.items,
    ];
  }

  // ---- Helpers. ----

  static University? _listed(List<University> universities, int id) {
    for (final university in universities) {
      if (university.id == id) return university;
    }
    return null;
  }

  static Field? _fieldById(List<Field> fields, int id) {
    for (final field in fields) {
      if (field.id == id) return field;
    }
    return null;
  }

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() load) async {
    try {
      return Right(await load());
    } on Object catch (e) {
      return Left(_failureOf(e));
    }
  }

  static Failure _failureOf(Object e) => switch (e) {
    // Nothing passes a cancel token, so a cancel can't happen; it is
    // treated as unknown rather than crash the mapper.
    RequestCancelledException() => const Failure.unknown(),
    AppException() => mapExceptionToFailure(e),
    _ => const Failure.unknown(),
  };
}
