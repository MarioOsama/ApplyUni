import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/data/repositories/comparison_repository_impl.dart';
import 'package:apply_uni_app/features/compare/domain/entities/add_to_comparison_result.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../compare_samples.dart';

List<int> _ids(ComparisonRepositoryImpl r) =>
    r.current.entries.map((e) => e.id).toList();

void main() {
  late ComparisonStore store;
  late ComparisonRepositoryImpl repository;

  setUp(() {
    store = ComparisonStore();
    repository = ComparisonRepositoryImpl(store);
  });

  test('add answers added, full and alreadyIn, and stores only the first', () {
    expect(
      repository.add(CompareSamples.entry(1)),
      AddToComparisonResult.added,
    );
    expect(
      repository.add(CompareSamples.entry(1)),
      AddToComparisonResult.alreadyIn,
    );
    repository
      ..add(CompareSamples.entry(2))
      ..add(CompareSamples.entry(3));
    expect(repository.add(CompareSamples.entry(4)), AddToComparisonResult.full);
    expect(_ids(repository), [1, 2, 3]);
  });

  test('remove, replace and update change the store', () {
    repository
      ..add(CompareSamples.entry(1))
      ..add(CompareSamples.entry(2))
      ..remove(1);
    expect(_ids(repository), [2]);

    repository.update(CompareSamples.entry(2, logoUrl: CompareSamples.logo));
    expect(repository.current.entries.single.logoUrl, CompareSamples.logo);

    repository.replace([CompareSamples.entry(7), CompareSamples.entry(8)]);
    expect(_ids(repository), [7, 8]);
    expect(store.current, repository.current);
  });

  test('watch hears every change, and none for a no-op', () {
    final seen = <Comparison>[];
    repository.watch().listen(seen.add);

    repository
      ..add(CompareSamples.entry(1))
      ..add(CompareSamples.entry(1))
      ..remove(9)
      ..remove(1);

    expect(seen, [
      CompareSamples.comparison([1]),
      Comparison.empty,
    ]);
  });
}
