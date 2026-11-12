import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:flutter_test/flutter_test.dart';

import '../compare_samples.dart';

void main() {
  late ComparisonStore store;

  setUp(() => store = ComparisonStore());

  test('starts empty', () => expect(store.current, Comparison.empty));

  test('each change goes out at once, with no event-loop turn', () {
    final seen = <Comparison>[];
    store.changes.listen(seen.add);

    store.set(CompareSamples.comparison([1]));
    expect(seen, [
      CompareSamples.comparison([1]),
    ]);
    expect(store.current, CompareSamples.comparison([1]));

    store.set(CompareSamples.comparison([1, 2]));
    expect(seen.length, 2);
  });

  test('an equal comparison says nothing', () {
    store.set(CompareSamples.comparison([1]));
    final seen = <Comparison>[];
    store.changes.listen(seen.add);

    store.set(CompareSamples.comparison([1]));

    expect(seen, isEmpty);
  });

  test('every listener hears it', () {
    var a = 0;
    var b = 0;
    store.changes.listen((_) => a++);
    store.changes.listen((_) => b++);
    store.set(CompareSamples.comparison([1]));
    expect([a, b], [1, 1]);
  });

  test('is not a UserDataScope: sign-out cannot clear it (R4)', () {
    // The store holds public data; being a scope would let the cleaner
    // wipe a guest's or a student's comparison on sign-out.
    expect(store, isNot(isA<UserDataScope>()));
  });
}
