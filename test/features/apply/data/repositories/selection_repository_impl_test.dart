import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_samples.dart';

const _draft = ApplicationDraft(
  ownerUserId: 'u1',
  fullName: 'A B',
  phoneDigits: '100',
);

List<int> _ids(Selection? s) => [
  for (final o in s?.universities ?? const <Offering>[]) o.universityId,
];

void main() {
  late SelectionStore store;
  late SelectionRepositoryImpl repository;

  setUp(() {
    store = SelectionStore();
    repository = SelectionRepositoryImpl(store);
  });

  test('watch gives the current value first, then every change', () async {
    final selection = ApplySamples.selection();
    repository.start(selection);
    final seen = <Selection?>[];
    final sub = repository.watch().listen(seen.add);
    await pumpEventQueue();
    repository.remove(1);
    await pumpEventQueue();
    expect(seen, [selection, null]);
    await sub.cancel();
  });

  test('start and replace set the selection; clear drops it and the draft', () {
    repository.start(ApplySamples.selection());
    expect(_ids(repository.current), [1]);
    repository.replace(ApplySamples.selection([1, 3]));
    expect(_ids(repository.current), [1, 3]);
    repository
      ..saveDraft(_draft)
      ..clear();
    expect(repository.current, isNull);
    expect(repository.draft, isNull);
  });

  group('toggle', () {
    test("adds a university that isn't picked, in the order picked", () {
      repository.start(ApplySamples.selection());
      expect(repository.toggle(ApplySamples.offering(4)), ToggleOutcome.added);
      expect(repository.toggle(ApplySamples.offering(2)), ToggleOutcome.added);
      expect(_ids(repository.current), [1, 4, 2]);
    });

    test('removes a picked one', () {
      repository.start(ApplySamples.selection([1, 2]));
      expect(
        repository.toggle(ApplySamples.offering(2)),
        ToggleOutcome.removed,
      );
      expect(_ids(repository.current), [1]);
    });

    test('removing the last one clears the selection (FR-009)', () {
      repository.start(ApplySamples.selection());
      expect(
        repository.toggle(ApplySamples.offering(1)),
        ToggleOutcome.cleared,
      );
      expect(repository.current, isNull);
    });

    test('at 5 a sixth changes nothing (FR-004); a picked one still goes', () {
      repository.start(ApplySamples.selection([1, 2, 3, 4, 5]));
      expect(
        repository.toggle(ApplySamples.offering(6)),
        ToggleOutcome.limitReached,
      );
      expect(_ids(repository.current), [1, 2, 3, 4, 5]);
      expect(
        repository.toggle(ApplySamples.offering(3)),
        ToggleOutcome.removed,
      );
    });

    test('with no selection: nothing', () {
      expect(
        repository.toggle(ApplySamples.offering(1)),
        ToggleOutcome.ignored,
      );
      expect(repository.current, isNull);
    });
  });

  group('remove', () {
    test('takes the university out; the last one clears', () {
      repository
        ..start(ApplySamples.selection([1, 2]))
        ..remove(1);
      expect(_ids(repository.current), [2]);
      repository.remove(2);
      expect(repository.current, isNull);
    });

    test("an id that isn't picked, or no selection: nothing", () {
      repository
        ..remove(1)
        ..start(ApplySamples.selection([1, 2]))
        ..remove(9);
      expect(_ids(repository.current), [1, 2]);
    });
  });

  group('draft', () {
    test('kept beside a selection only', () {
      repository.saveDraft(_draft);
      expect(repository.draft, isNull);
      repository
        ..start(ApplySamples.selection())
        ..saveDraft(_draft);
      expect(repository.draft, _draft);
    });

    test('goes when the last university is removed', () {
      repository
        ..start(ApplySamples.selection())
        ..saveDraft(_draft)
        ..remove(1);
      expect(repository.draft, isNull);
    });
  });
}
