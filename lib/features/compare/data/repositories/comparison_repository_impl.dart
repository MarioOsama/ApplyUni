import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/domain/entities/add_to_comparison_result.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:apply_uni_app/features/compare/domain/repositories/comparison_repository.dart';

/// [ComparisonRepository] over the in-memory [ComparisonStore].
class ComparisonRepositoryImpl implements ComparisonRepository {
  /// Creates the repository.
  const ComparisonRepositoryImpl(this._store);

  final ComparisonStore _store;

  @override
  Comparison get current => _store.current;

  @override
  Stream<Comparison> watch() => _store.changes;

  @override
  AddToComparisonResult add(ComparedProgramme entry) {
    final addition = _store.current.add(entry);
    _store.set(addition.comparison);
    return addition.result;
  }

  @override
  void remove(int programmeId) =>
      _store.set(_store.current.remove(programmeId));

  @override
  void replace(List<ComparedProgramme> entries) =>
      _store.set(_store.current.replaceWith(entries));

  @override
  void update(ComparedProgramme entry) =>
      _store.set(_store.current.update(entry));
}
