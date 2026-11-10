import 'package:apply_uni_app/core/utils/bounded_pool.dart';
import 'package:apply_uni_app/features/catalogue/data/datasources/catalogue_remote_data_source.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';

/// Reads every programme of a field and groups them by university (spec
/// 005 U.2, research R6).
///
/// No endpoint answers a field grouped by university and pages hold 15, so
/// every page of every department id in the field is read, at most
/// [BoundedPool.limit] at a time (4: the dev server gains nothing past it).
class FieldResultsLoader {
  /// Creates a loader over [_dataSource], sharing the repository's [_pool].
  const FieldResultsLoader(this._dataSource, this._pool);

  final CatalogueRemoteDataSource _dataSource;
  final BoundedPool _pool;

  /// [field]'s programmes at [levelId] (null = every level), grouped.
  ///
  /// Groups follow [listed]'s order; universities missing from it come
  /// after, by name, with `listed: null`. Programmes keep catalogue order.
  /// Throws the data source's exception when any page fails: partial counts
  /// would be wrong, so there is no partial result.
  Future<FieldResults> load(
    Field field,
    int? levelId,
    List<University> listed,
  ) async {
    final perId = await Future.wait([
      for (final id in field.departmentIds) _allPages(id, levelId),
    ], eagerError: true);
    return FieldResults(
      field: field,
      levelId: levelId,
      groups: _group([for (final pages in perId) ...pages], listed),
    );
  }

  // Page 1 gives the id's lastPage; the other pages go through the pool
  // once it has arrived. The follow-up is chained outside page 1's job,
  // never awaited inside it, so a pool of 1 can't deadlock.
  Future<List<Programme>> _allPages(int departmentId, int? levelId) async {
    final first = await _pool.run(() => _page(departmentId, levelId, 1));
    final rest = await _pool.runAll([
      for (var page = 2; page <= first.lastPage; page++)
        () => _page(departmentId, levelId, page),
    ]);
    return [
      ...first.items,
      for (final page in rest) ...page.items,
    ];
  }

  Future<ProgrammePage> _page(int departmentId, int? levelId, int page) async {
    final model = await _dataSource.getProgrammes(
      departmentId: departmentId,
      degreeId: levelId,
      page: page,
    );
    return model.toEntity();
  }

  static List<UniversityProgrammes> _group(
    List<Programme> programmes,
    List<University> listed,
  ) {
    final byUniversity = <int, ({UniversityRef ref, List<Programme> items})>{};
    for (final programme in programmes) {
      byUniversity
          .putIfAbsent(
            programme.university.id,
            () => (ref: programme.university, items: <Programme>[]),
          )
          .items
          .add(programme);
    }

    final groups = <UniversityProgrammes>[];
    for (final university in listed) {
      final entry = byUniversity.remove(university.id);
      if (entry == null) continue;
      groups.add(
        UniversityProgrammes(
          university: entry.ref,
          listed: university,
          programmes: entry.items,
        ),
      );
    }
    final unlisted = byUniversity.values.toList()
      ..sort(
        (a, b) => a.ref.name.toLowerCase().compareTo(b.ref.name.toLowerCase()),
      );
    return [
      ...groups,
      for (final entry in unlisted)
        UniversityProgrammes(
          university: entry.ref,
          listed: null,
          programmes: entry.items,
        ),
    ];
  }
}
