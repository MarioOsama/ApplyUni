import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/saved/data/saved_store.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_fetch.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../apply/apply_samples.dart';
import '../saved_samples.dart';

SavedFetchResult _ok(List<SavedProgramme> rows) => Right(SavedFetch(rows));

SavedLoaded _loaded(SavedStore store) => store.current as SavedLoaded;

List<int> _ids(SavedStore store) =>
    _loaded(store).programmes.map((r) => r.programmeId).toList();

void main() {
  late SavedStore store;

  setUp(() => store = SavedStore());

  Future<void> loadRows(List<int> ids) async {
    await store.load(
      () async => _ok([for (final id in ids) SavedSamples.row(id)]),
    );
  }

  test('starts idle', () {
    expect(store.current, const SavedIdle());
    expect(store.generation, 0);
  });

  group('load', () {
    test('idle → loading → loaded, each change goes out at once', () async {
      final seen = <SavedState>[];
      store.changes.listen(seen.add);
      final rows = [SavedSamples.row(1), SavedSamples.row(2)];

      final result = await store.load(() async => _ok(rows));

      expect(result.getRight().toNullable(), rows);
      expect(seen, [const SavedLoading(), SavedLoaded(rows)]);
      expect(store.current, SavedLoaded(rows));
    });

    test('concurrent calls share one request', () async {
      final completer = Completer<SavedFetchResult>();
      var calls = 0;
      Future<SavedFetchResult> fetch() {
        calls++;
        return completer.future;
      }

      final a = store.load(fetch);
      final b = store.load(fetch);
      expect(identical(a, b), isTrue);
      completer.complete(_ok([SavedSamples.row(1)]));
      await Future.wait([a, b]);

      expect(calls, 1);
    });

    test('loaded: the list in memory, no new request', () async {
      await loadRows([1]);
      var calls = 0;
      final result = await store.load(() async {
        calls++;
        return _ok(const []);
      });
      expect(calls, 0);
      expect(result.getRight().toNullable()?.single.programmeId, 1);
    });

    test('refresh asks again and keeps the list on screen meanwhile', () async {
      await loadRows([1]);
      final seen = <SavedState>[];
      store.changes.listen(seen.add);
      final completer = Completer<SavedFetchResult>();

      final refreshing = store.load(() => completer.future, refresh: true);
      expect(store.current, isA<SavedLoaded>());
      completer.complete(_ok([SavedSamples.row(2), SavedSamples.row(1)]));
      await refreshing;

      expect(_ids(store), [2, 1]);
      expect(seen.whereType<SavedLoading>(), isEmpty);
    });

    test('a refresh while one is in flight starts a new one; the older '
        'answer is not applied', () async {
      final first = Completer<SavedFetchResult>();
      final second = Completer<SavedFetchResult>();
      final a = store.load(() => first.future);
      final b = store.load(() => second.future, refresh: true);
      expect(identical(a, b), isFalse);

      second.complete(_ok([SavedSamples.row(2)]));
      await b;
      first.complete(_ok([SavedSamples.row(1)]));
      await a;

      expect(_ids(store), [2]);
    });

    test('a first failure leaves SavedFailed; asking again retries', () async {
      const failure = Failure.network();
      await store.load(() async => const Left(failure));
      expect(store.current, const SavedFailed(failure));

      await store.load(() async => _ok([SavedSamples.row(1)]));
      expect(_ids(store), [1]);
    });

    test(
      'a failed refresh keeps the loaded list and returns the failure',
      () async {
        await loadRows([1]);
        final result = await store.load(
          () async => const Left(Failure.timeout()),
          refresh: true,
        );
        expect(
          result,
          const Left<Failure, List<SavedProgramme>>(Failure.timeout()),
        );
        expect(_ids(store), [1]);
      },
    );
  });

  group('left the catalogue (FR-034, PROVISIONAL shape)', () {
    SavedFetchResult fetch(List<int> rows, List<int> left) => Right(
      SavedFetch(
        [for (final id in rows) SavedSamples.row(id, name: 'Name $id')],
        leftCatalogueIds: left,
      ),
    );

    List<int> leftOf(SavedStore s) => [
      for (final row in _loaded(s).leftCatalogue) row.programmeId,
    ];

    test('a refresh that reports a held programme drops it and names it from '
        'the previous list, once', () async {
      await loadRows([1, 2, 3]);
      final seen = <SavedState>[];
      store.changes.listen(seen.add);

      await store.load(() async => fetch([1, 3], [2]), refresh: true);

      expect(_ids(store), [1, 3]);
      expect(leftOf(store), [2]);
      expect(_loaded(store).leftCatalogue.single.name, 'Diploma in Accounting');
      expect(seen, hasLength(1), reason: 'one change carries it');
      // Any later change no longer carries it.
      store.removeOptimistic(1);
      expect(leftOf(store), isEmpty);
    });

    test('several are named in the order the server reported them', () async {
      await loadRows([1, 2, 3]);
      await store.load(() async => fetch([2], [3, 1]), refresh: true);
      expect(leftOf(store), [3, 1]);
    });

    test('a first load has no previous list: dropped silently', () async {
      await store.load(() async => fetch([1], [2]));
      expect(_ids(store), [1]);
      expect(leftOf(store), isEmpty);
    });

    test('an id the previous list did not hold is dropped silently', () async {
      await loadRows([1, 2]);
      await store.load(() async => fetch([1, 2], [99]), refresh: true);
      expect(leftOf(store), isEmpty);
    });

    test('a programme merely missing from the reply is not reported', () async {
      await loadRows([1, 2, 3]);
      await store.load(() async => fetch([1, 3], const []), refresh: true);
      expect(_ids(store), [1, 3]);
      expect(leftOf(store), isEmpty);
    });

    test('a failed refresh reports nothing and keeps the list', () async {
      await loadRows([1, 2]);
      await store.load(
        () async => const Left(Failure.network()),
        refresh: true,
      );
      expect(_ids(store), [1, 2]);
      expect(leftOf(store), isEmpty);
    });

    test('a programme the student is removing is not "left"', () async {
      await loadRows([1, 2]);
      store.removeOptimistic(2);
      await store.load(() async => fetch([1], [2]), refresh: true);
      expect(leftOf(store), isEmpty);
    });

    test('a load that lands after a sign-out reports nothing', () async {
      await loadRows([1, 2]);
      final late = Completer<SavedFetchResult>();
      final pending = store.load(() => late.future, refresh: true);
      store.clear();
      late.complete(fetch([1], [2]));
      await pending;
      expect(store.current, const SavedIdle());
    });
  });

  group('optimistic add', () {
    setUp(() => loadRows([1, 2]));

    test('insert goes to the top and marks the programme pending', () {
      expect(store.insert(SavedSamples.optimistic(9)), isTrue);
      expect(_ids(store), [9, 1, 2]);
      expect(_loaded(store).isPending(9), isTrue);
      expect(_loaded(store).programmes.first.entryId, isNull);
    });

    test('insert at an index; an index past the end is clamped', () {
      store
        ..insert(SavedSamples.optimistic(8), at: 1)
        ..insert(SavedSamples.optimistic(9), at: 99);
      expect(_ids(store), [1, 8, 2, 9]);
      store.insert(SavedSamples.optimistic(7), at: -3);
      expect(_ids(store).first, 7);
    });

    test('a programme already there is not inserted twice', () {
      expect(store.insert(SavedSamples.optimistic(1)), isFalse);
      expect(_ids(store), [1, 2]);
      expect(_loaded(store).pending, isEmpty);
    });

    test('confirm fills the entry id and date and clears pending', () {
      final generation = store.generation;
      store.insert(SavedProgramme.fromProgramme(ApplySamples.programme(id: 9)));
      final at = DateTime.utc(2026, 11, 11, 10);

      store.confirm(9, entryId: 55, savedAt: at, generation: generation);

      final row = _loaded(store).programmes.first;
      expect(row.entryId, 55);
      expect(row.savedAt, at);
      expect(_loaded(store).pending, isEmpty);
    });

    test('rollbackInsert takes the row out and clears pending', () {
      final generation = store.generation;
      store
        ..insert(SavedSamples.optimistic(9))
        ..rollbackInsert(9, generation: generation);
      expect(_ids(store), [1, 2]);
      expect(_loaded(store).pending, isEmpty);
    });

    test('while not loaded, insert does nothing', () {
      final fresh = SavedStore();
      expect(fresh.insert(SavedSamples.optimistic(9)), isFalse);
      expect(fresh.current, const SavedIdle());
    });
  });

  group('optimistic remove', () {
    setUp(() => loadRows([1, 2, 3]));

    test('removeOptimistic returns the row and its index, and marks it '
        'pending', () {
      final removed = store.removeOptimistic(2)!;
      expect(removed.row.programmeId, 2);
      expect(removed.index, 1);
      expect(_ids(store), [1, 3]);
      expect(_loaded(store).isPending(2), isTrue);
    });

    test('restore puts it back at its index and clears pending', () {
      final generation = store.generation;
      final removed = store.removeOptimistic(2)!;
      store.restore(removed.row, removed.index, generation: generation);
      expect(_ids(store), [1, 2, 3]);
      expect(_loaded(store).pending, isEmpty);
    });

    test('restore at an index past the end is clamped', () {
      final generation = store.generation;
      final removed = store.removeOptimistic(3)!;
      store
        ..removeOptimistic(2)
        ..restore(removed.row, removed.index, generation: generation);
      expect(_ids(store), [1, 3]);
    });

    test('completeRemove only clears pending', () {
      final generation = store.generation;
      store
        ..removeOptimistic(2)
        ..completeRemove(2, generation: generation);
      expect(_ids(store), [1, 3]);
      expect(_loaded(store).pending, isEmpty);
    });

    test('a programme that is not there, or an unloaded list: null', () {
      expect(store.removeOptimistic(99), isNull);
      expect(SavedStore().removeOptimistic(1), isNull);
    });
  });

  group('a load that lands while a write is in flight', () {
    test('an add the server does not list yet stays on top', () async {
      await loadRows([1]);
      store.insert(SavedSamples.optimistic(9));

      await store.load(
        () async => _ok([SavedSamples.row(1)]),
        refresh: true,
      );

      expect(_ids(store), [9, 1]);
      expect(_loaded(store).isPending(9), isTrue);
    });

    test('a removal the server has not applied yet stays removed', () async {
      await loadRows([1, 2]);
      store.removeOptimistic(2);

      await store.load(
        () async => _ok([SavedSamples.row(1), SavedSamples.row(2)]),
        refresh: true,
      );

      expect(_ids(store), [1]);
      expect(_loaded(store).isPending(2), isTrue);
    });
  });

  group('cleared on sign-out and on expiry', () {
    for (final (name, clear) in <(String, Future<void> Function(SavedStore))>[
      ('sign-out', (s) => s.onSignedOut()),
      ('session expiry', (s) => s.onSessionExpired()),
    ]) {
      test('$name: back to idle, and the stream says so', () async {
        await loadRows([1]);
        final seen = <SavedState>[];
        store.changes.listen(seen.add);

        await clear(store);

        expect(store.current, const SavedIdle());
        expect(seen, [const SavedIdle()]);
        expect(store.generation, 1);
      });
    }

    test('it is a UserDataScope', () {
      expect(store, isA<UserDataScope>());
    });
  });

  group('race guard: nothing started before a clear changes the store after '
      'it', () {
    test('a load that resolves after sign-out does not refill', () async {
      final completer = Completer<SavedFetchResult>();
      final pending = store.load(() => completer.future);

      await store.onSignedOut();
      completer.complete(_ok([SavedSamples.row(1)]));
      await pending;

      expect(store.current, const SavedIdle());
    });

    test('a failed load that resolves after expiry does not fail the '
        'store', () async {
      final completer = Completer<SavedFetchResult>();
      final pending = store.load(() => completer.future);

      await store.onSessionExpired();
      completer.complete(const Left(Failure.unauthorized()));
      await pending;

      expect(store.current, const SavedIdle());
    });

    test(
      "the next student's load is not overwritten by the old one",
      () async {
        final old = Completer<SavedFetchResult>();
        final oldLoad = store.load(() => old.future);
        await store.onSignedOut();
        await loadRows([5]);

        old.complete(_ok([SavedSamples.row(1)]));
        await oldLoad;

        expect(_ids(store), [5]);
      },
    );

    test('a write closing after sign-out changes nothing', () async {
      await loadRows([1, 2]);
      final generation = store.generation;
      store.insert(SavedSamples.optimistic(9));
      final removed = store.removeOptimistic(2)!;
      await store.onSignedOut();
      await loadRows([1, 2]);

      store
        ..confirm(
          9,
          entryId: 1,
          savedAt: DateTime.utc(2026),
          generation: generation,
        )
        ..rollbackInsert(9, generation: generation)
        ..restore(removed.row, removed.index, generation: generation)
        ..completeRemove(2, generation: generation);

      expect(_ids(store), [1, 2]);
      expect(_loaded(store).pending, isEmpty);
    });
  });
}
