import 'package:apply_uni_app/features/compare/domain/entities/add_to_comparison_result.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../compare_samples.dart';

List<int> _ids(Comparison c) => c.entries.map((e) => e.id).toList();

void main() {
  test('starts empty', () {
    expect(Comparison.empty.isEmpty, isTrue);
    expect(Comparison.empty.length, 0);
    expect(Comparison.max, 3);
  });

  group('add', () {
    test('appends in the order added', () {
      var comparison = Comparison.empty;
      for (final id in [5, 2, 9]) {
        final addition = comparison.add(CompareSamples.entry(id));
        expect(addition.result, AddToComparisonResult.added);
        comparison = addition.comparison;
      }
      expect(_ids(comparison), [5, 2, 9]);
      expect(comparison.isFull, isTrue);
    });

    test('a fourth is full and changes nothing', () {
      final three = CompareSamples.comparison([1, 2, 3]);
      final addition = three.add(CompareSamples.entry(4));
      expect(addition.result, AddToComparisonResult.full);
      expect(addition.comparison, three);
    });

    test('a repeated id is alreadyIn, even when full', () {
      final three = CompareSamples.comparison([1, 2, 3]);
      final addition = three.add(CompareSamples.entry(2));
      expect(addition.result, AddToComparisonResult.alreadyIn);
      expect(addition.comparison, three);
    });

    test('does not change the comparison it was called on', () {
      final one = CompareSamples.comparison([1])..add(CompareSamples.entry(2));
      expect(_ids(one), [1]);
    });
  });

  group('remove', () {
    test('drops the programme and keeps the order of the rest', () {
      final comparison = CompareSamples.comparison([1, 2, 3]).remove(2);
      expect(_ids(comparison), [1, 3]);
      expect(comparison.contains(2), isFalse);
    });

    test('a programme that is not in changes nothing', () {
      final comparison = CompareSamples.comparison([1, 2]);
      expect(comparison.remove(7), same(comparison));
    });

    test('makes room again after full', () {
      final comparison = CompareSamples.comparison([1, 2, 3]).remove(1);
      expect(
        comparison.add(CompareSamples.entry(4)).result,
        isNot(
          AddToComparisonResult.full,
        ),
      );
    });
  });

  group('replaceWith', () {
    test('keeps the order', () {
      final comparison = CompareSamples.comparison([1]).replaceWith([
        CompareSamples.entry(9),
        CompareSamples.entry(4),
      ]);
      expect(_ids(comparison), [9, 4]);
    });

    test('keeps the first three, and each id once', () {
      final comparison = Comparison.empty.replaceWith([
        for (final id in [3, 3, 1, 2, 7]) CompareSamples.entry(id),
      ]);
      expect(_ids(comparison), [3, 1, 2]);
    });

    test('an empty list empties it', () {
      expect(
        CompareSamples.comparison([1]).replaceWith(const []).isEmpty,
        isTrue,
      );
    });
  });

  group('update', () {
    test('swaps the programme and logo in place', () {
      final fresh = CompareSamples.entry(2, logoUrl: CompareSamples.logo);
      final comparison = CompareSamples.comparison([1, 2, 3]).update(fresh);
      expect(_ids(comparison), [1, 2, 3]);
      expect(comparison.entries[1], fresh);
      expect(comparison.entries[1].logoUrl, CompareSamples.logo);
      expect(comparison.entries[0].logoUrl, isNull);
    });

    test('a programme that is not in is not added', () {
      final comparison = CompareSamples.comparison([1]);
      expect(comparison.update(CompareSamples.entry(5)), same(comparison));
    });
  });

  test('entries cannot be changed from outside', () {
    final comparison = CompareSamples.comparison([1]);
    expect(
      () => comparison.entries.add(CompareSamples.entry(2)),
      throwsUnsupportedError,
    );
  });

  test('two comparisons of the same entries are equal', () {
    expect(
      CompareSamples.comparison([1, 2]),
      CompareSamples.comparison([1, 2]),
    );
    expect(
      CompareSamples.comparison([1, 2]),
      isNot(CompareSamples.comparison([2, 1])),
    );
  });
}
