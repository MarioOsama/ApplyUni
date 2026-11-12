import 'dart:async';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/saved/data/datasources/saved_remote_data_source.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_entry_model.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_item_model.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_program_model.dart';
import 'package:apply_uni_app/features/saved/data/repositories/saved_repository_impl.dart';
import 'package:apply_uni_app/features/saved/data/saved_store.dart';
import 'package:apply_uni_app/features/saved/domain/entities/save_outcome.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../auth/auth_api_harness.dart';
import '../../saved_fixtures.dart';
import '../../saved_mocks.dart';
import '../../saved_samples.dart';

WishlistItemModel _item(int programmeId, {String? logo}) => WishlistItemModel(
  id: programmeId + 1000,
  programId: programmeId,
  createdDate: '2026-11-10T14:30:31',
  program: WishlistProgramModel(
    id: programmeId,
    name: 'Diploma in Accounting',
    universityId: 1,
    universityName: 'APU',
    universityLogoUrl: logo,
  ),
);

WishlistEntryModel _entry(int programmeId) => WishlistEntryModel(
  id: 77,
  programId: programmeId,
  createdDate: '2026-11-11T10:00:00+02:00',
);

SavedLoaded _loaded(SavedStore store) => store.current as SavedLoaded;

List<int> _ids(SavedStore store) =>
    _loaded(store).programmes.map((r) => r.programmeId).toList();

void main() {
  group('over the captured replies', () {
    late AuthApiHarness api;
    late SavedStore store;
    late SavedRepositoryImpl repository;

    setUp(() {
      api = AuthApiHarness();
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      store = SavedStore();
      repository = SavedRepositoryImpl(
        remote: SavedRemoteDataSource(api.client),
        store: store,
        logger: MockAppLogger(),
      );
    });

    tearDown(() => api.dispose());

    Future<void> loadThree() async {
      api.adapter.enqueue(savedResponse('wishlist_list_three_200'));
      await repository.load();
    }

    test('wishlist_list_three_200: three rows, newest first, loaded', () async {
      api.adapter.enqueue(savedResponse('wishlist_list_three_200'));

      final result = await repository.load();

      expect(result.getRight().toNullable()?.map((r) => r.programmeId), [
        367,
        29,
        272,
      ]);
      expect(repository.current, isA<SavedLoaded>());
    });

    test('wishlist_list_empty_200: loaded and empty', () async {
      api.adapter.enqueue(savedResponse('wishlist_list_empty_200'));
      expect((await repository.load()).isRight(), isTrue);
      expect(_loaded(store).programmes, isEmpty);
    });

    test('the PROVISIONAL null-programme item is dropped', () async {
      api.adapter.enqueue(
        savedResponse('wishlist_item_null_program_PROVISIONAL'),
      );
      await repository.load();
      expect(_ids(store), [367, 29]);
      // A first load has no previous list to name it from.
      expect(_loaded(store).leftCatalogue, isEmpty);
    });

    test('the PROVISIONAL null-programme item of a held programme: dropped '
        'and named from the list before the refresh (FR-034)', () async {
      await loadThree();
      api.adapter.enqueue(
        savedResponse('wishlist_item_null_program_PROVISIONAL'),
      );

      await repository.load(refresh: true);

      expect(_ids(store), [367, 29]);
      final left = _loaded(store).leftCatalogue;
      expect(left.map((r) => r.programmeId), [272]);
      // The name is the one the previous list had, not the reply's.
      expect(left.single.name, 'Diploma in Accounting');
    });

    test('a programme missing from the reply (removed elsewhere) is dropped '
        'with no notice', () async {
      await loadThree();
      api.adapter.enqueue(savedResponse('wishlist_list_empty_200'));

      await repository.load(refresh: true);

      expect(_ids(store), isEmpty);
      expect(_loaded(store).leftCatalogue, isEmpty);
    });

    test('wishlist_no_token_401: UnauthorizedFailure, state failed', () async {
      api.adapter.enqueue(savedResponse('wishlist_no_token_401'));
      final result = await repository.load();
      expect(result.getLeft().toNullable(), const Failure.unauthorized());
      expect(repository.current, isA<SavedFailed>());
    });

    test(
      "wishlist_add_200: saved; the row takes the server's entry",
      () async {
        api.adapter.enqueue(savedResponse('wishlist_list_empty_200'));
        await repository.load();
        api.adapter.enqueue(savedResponse('wishlist_add_200'));

        final result = await repository.save(SavedSamples.optimistic(272));

        expect(result.getRight().toNullable(), SaveOutcome.saved);
        final row = _loaded(store).programmes.single;
        expect(row.entryId, 1);
        expect(row.savedAt, DateTime.utc(2026, 11, 10, 12, 30, 29, 683, 845));
        expect(_loaded(store).pending, isEmpty);
      },
    );

    test('wishlist_add_again_200: saving an unlisted programme again is '
        'saved too', () async {
      api.adapter.enqueue(savedResponse('wishlist_list_empty_200'));
      await repository.load();
      api.adapter.enqueue(savedResponse('wishlist_add_again_200'));
      final result = await repository.save(SavedSamples.optimistic(272));
      expect(result.getRight().toNullable(), SaveOutcome.saved);
    });

    test('wishlist_add_unknown_program_400: programmeGone, row rolled '
        'back', () async {
      api.adapter.enqueue(savedResponse('wishlist_list_empty_200'));
      await repository.load();
      api.adapter.enqueue(savedResponse('wishlist_add_unknown_program_400'));

      final result = await repository.save(SavedSamples.optimistic(999999));

      expect(result.getRight().toNullable(), SaveOutcome.programmeGone);
      expect(_loaded(store).programmes, isEmpty);
      expect(_loaded(store).pending, isEmpty);
    });

    test('wishlist_remove_200: removed, the row stays gone', () async {
      await loadThree();
      api.adapter.enqueue(savedResponse('wishlist_remove_200'));

      final result = await repository.remove(367);

      expect(result.getRight().toNullable(), RemoveOutcome.removed);
      expect(_ids(store), [29, 272]);
      expect(_loaded(store).pending, isEmpty);
    });

    test('wishlist_remove_not_saved_400: removed (already gone)', () async {
      await loadThree();
      api.adapter.enqueue(savedResponse('wishlist_remove_not_saved_400'));
      final result = await repository.remove(367);
      expect(result.getRight().toNullable(), RemoveOutcome.removed);
      expect(_ids(store), [29, 272]);
    });

    test('wishlist_no_token_401 on a remove: the row returns at its '
        'place', () async {
      await loadThree();
      api.adapter.enqueue(savedResponse('wishlist_no_token_401'));

      final result = await repository.remove(29);

      expect(result.getLeft().toNullable(), const Failure.unauthorized());
      expect(_ids(store), [367, 29, 272]);
    });
  });

  group('over a mocked data source', () {
    late MockSavedRemoteDataSource remote;
    late SavedStore store;
    late SavedRepositoryImpl repository;

    setUp(() {
      remote = MockSavedRemoteDataSource();
      store = SavedStore();
      repository = SavedRepositoryImpl(
        remote: remote,
        store: store,
        logger: MockAppLogger(),
      );
    });

    Future<void> loadRows(List<int> ids) async {
      when(remote.list).thenAnswer((_) async => ids.map(_item).toList());
      await repository.load(refresh: true);
    }

    group('load', () {
      test('loaded and not refresh: the list in memory, no call', () async {
        await loadRows([1, 2]);
        clearInteractions(remote);

        final result = await repository.load();

        expect(result.getRight().toNullable()?.length, 2);
        verifyNever(remote.list);
      });

      test('concurrent loads make one call', () async {
        final completer = Completer<List<WishlistItemModel>>();
        when(remote.list).thenAnswer((_) => completer.future);

        final a = repository.load();
        final b = repository.load();
        completer.complete([_item(1)]);
        await Future.wait([a, b]);

        verify(remote.list).called(1);
      });

      test('refresh calls again', () async {
        await loadRows([1]);
        await loadRows([1, 2]);
        verify(remote.list).called(2);
        expect(_ids(store), [1, 2]);
      });

      for (final (name, error, failure) in <(String, Exception, Failure)>[
        ('network', const NetworkException(), const Failure.network()),
        ('timeout', const TimeoutException(), const Failure.timeout()),
        (
          'unauthorized',
          const UnauthorizedException(),
          const Failure.unauthorized(),
        ),
        (
          'server',
          const ServerException(500, 'boom'),
          const Failure.server(statusCode: 500, message: 'boom'),
        ),
        ('parse', const ParseException(), const Failure.unknown()),
      ]) {
        test('$name failure: Left, and the state is failed', () async {
          when(remote.list).thenThrow(error);

          final result = await repository.load();

          expect(result.getLeft().toNullable(), failure);
          expect(repository.current, SavedFailed(failure));
        });
      }

      test(
        'a non-AppException is an unknown failure; nothing throws',
        () async {
          when(remote.list).thenThrow(StateError('x'));
          final result = await repository.load();
          expect(result.getLeft().toNullable(), const Failure.unknown());
        },
      );

      test('a failed refresh keeps the loaded list and returns the failure '
          '(the page shows a snackbar)', () async {
        await loadRows([1]);
        when(remote.list).thenThrow(const NetworkException());

        final result = await repository.load(refresh: true);

        expect(result.getLeft().toNullable(), const Failure.network());
        expect(_ids(store), [1]);
      });

      test('watch emits every change', () async {
        final seen = <SavedState>[];
        repository.watch().listen(seen.add);
        await loadRows([1]);
        expect(seen.first, const SavedLoading());
        expect(seen.last, isA<SavedLoaded>());
      });
    });

    group('save', () {
      setUp(() => loadRows([1, 2]));

      test('the row is in at once, at the top, pending, and confirmed on '
          '200', () async {
        final completer = Completer<WishlistEntryModel?>();
        when(() => remote.add(9)).thenAnswer((_) => completer.future);

        final future = repository.save(SavedSamples.optimistic(9));

        expect(_ids(store), [9, 1, 2]);
        expect(_loaded(store).isPending(9), isTrue);
        completer.complete(_entry(9));
        expect((await future).getRight().toNullable(), SaveOutcome.saved);
        expect(_loaded(store).programmes.first.entryId, 77);
        expect(_loaded(store).pending, isEmpty);
      });

      test('at an index: Undo puts the row back where it was', () async {
        when(() => remote.add(9)).thenAnswer((_) async => _entry(9));
        await repository.save(SavedSamples.optimistic(9), at: 1);
        expect(_ids(store), [1, 9, 2]);
      });

      test('already saved: saved, and no call', () async {
        final result = await repository.save(SavedSamples.optimistic(1));
        expect(result.getRight().toNullable(), SaveOutcome.saved);
        verifyNever(() => remote.add(any()));
      });

      test('"Program not found.": programmeGone and the row rolled '
          'back', () async {
        when(() => remote.add(9)).thenAnswer((_) async => null);

        final result = await repository.save(SavedSamples.optimistic(9));

        expect(result.getRight().toNullable(), SaveOutcome.programmeGone);
        expect(_ids(store), [1, 2]);
        expect(_loaded(store).pending, isEmpty);
      });

      for (final (name, error, failure) in <(String, Exception, Failure)>[
        ('network', const NetworkException(), const Failure.network()),
        ('timeout', const TimeoutException(), const Failure.timeout()),
        (
          'unauthorized',
          const UnauthorizedException(),
          const Failure.unauthorized(),
        ),
        (
          'server',
          const ServerException(500, 'boom'),
          const Failure.server(statusCode: 500, message: 'boom'),
        ),
      ]) {
        test('$name failure: Left and the row rolled back', () async {
          when(() => remote.add(9)).thenThrow(error);

          final result = await repository.save(SavedSamples.optimistic(9));

          expect(result.getLeft().toNullable(), failure);
          expect(_ids(store), [1, 2]);
          expect(_loaded(store).pending, isEmpty);
        });
      }

      test('a logo-less row triggers one quiet refresh that brings the '
          "server's logo", () async {
        when(() => remote.add(9)).thenAnswer((_) async => _entry(9));
        clearInteractions(remote);
        when(remote.list).thenAnswer(
          (_) async => [
            _item(9, logo: 'https://example.com/logo.webp'),
            _item(1),
            _item(2),
          ],
        );

        await repository.save(SavedSamples.optimistic(9));
        await pumpEventQueue();

        verify(remote.list).called(1);
        expect(
          _loaded(store).programmes.first.universityLogoUrl,
          Uri.parse('https://example.com/logo.webp'),
        );
      });

      test('a row that has a logo triggers no refresh', () async {
        when(() => remote.add(9)).thenAnswer((_) async => _entry(9));
        clearInteractions(remote);
        final row = SavedProgramme(
          programmeId: 9,
          savedAt: DateTime.utc(2026),
          name: 'Diploma in Accounting',
          universityId: 1,
          universityName: 'APU',
          universityLogoUrl: Uri.parse('https://example.com/logo.webp'),
        );

        await repository.save(row);
        await pumpEventQueue();

        verifyNever(remote.list);
      });

      test('a failing background refresh leaves the list as it is', () async {
        when(() => remote.add(9)).thenAnswer((_) async => _entry(9));
        when(remote.list).thenThrow(const NetworkException());

        final result = await repository.save(SavedSamples.optimistic(9));
        await pumpEventQueue();

        expect(result.getRight().toNullable(), SaveOutcome.saved);
        expect(repository.current, isA<SavedLoaded>());
        expect(_ids(store), [9, 1, 2]);
      });

      test('no refresh when the store was cleared meanwhile', () async {
        final completer = Completer<WishlistEntryModel?>();
        when(() => remote.add(9)).thenAnswer((_) => completer.future);
        final future = repository.save(SavedSamples.optimistic(9));
        await store.onSignedOut();
        clearInteractions(remote);

        completer.complete(_entry(9));
        await future;
        await pumpEventQueue();

        verifyNever(remote.list);
      });

      test('a retry after a failure works', () async {
        when(() => remote.add(9)).thenThrow(const NetworkException());
        await repository.save(SavedSamples.optimistic(9));
        when(() => remote.add(9)).thenAnswer((_) async => _entry(9));

        final result = await repository.save(SavedSamples.optimistic(9));

        expect(result.getRight().toNullable(), SaveOutcome.saved);
        expect(_ids(store), [9, 1, 2]);
      });

      test('a failure after sign-out does not touch the new list', () async {
        final completer = Completer<WishlistEntryModel?>();
        when(() => remote.add(9)).thenAnswer((_) => completer.future);
        final future = repository.save(SavedSamples.optimistic(9));

        await store.onSignedOut();
        await loadRows([9, 5]);
        completer.completeError(const NetworkException());
        await future;

        // The new student's own row 9 is still there.
        expect(_ids(store), [9, 5]);
      });
    });

    group('save while the list is not loaded', () {
      setUp(() => store.clear());

      test('the server is still called; the store stays idle', () async {
        when(() => remote.add(9)).thenAnswer((_) async => _entry(9));

        final result = await repository.save(SavedSamples.optimistic(9));

        expect(result.getRight().toNullable(), SaveOutcome.saved);
        verify(() => remote.add(9)).called(1);
        expect(repository.current, const SavedIdle());
      });

      test('a failure leaves the store idle too', () async {
        when(() => remote.add(9)).thenThrow(const NetworkException());
        final result = await repository.save(SavedSamples.optimistic(9));
        expect(result.getLeft().toNullable(), const Failure.network());
        expect(repository.current, const SavedIdle());
      });
    });

    group('remove', () {
      setUp(() => loadRows([1, 2, 3]));

      test('the row is gone at once and stays gone on success', () async {
        final completer = Completer<void>();
        when(() => remote.remove(2)).thenAnswer((_) => completer.future);

        final future = repository.remove(2);

        expect(_ids(store), [1, 3]);
        expect(_loaded(store).isPending(2), isTrue);
        completer.complete();
        expect((await future).getRight().toNullable(), RemoveOutcome.removed);
        expect(_ids(store), [1, 3]);
        expect(_loaded(store).pending, isEmpty);
      });

      for (final (name, error, failure) in <(String, Exception, Failure)>[
        ('network', const NetworkException(), const Failure.network()),
        ('timeout', const TimeoutException(), const Failure.timeout()),
        (
          'server',
          const ServerException(500, 'boom'),
          const Failure.server(statusCode: 500, message: 'boom'),
        ),
      ]) {
        test('$name failure: Left and the row restored at its index', () async {
          when(() => remote.remove(2)).thenThrow(error);

          final result = await repository.remove(2);

          expect(result.getLeft().toNullable(), failure);
          expect(_ids(store), [1, 2, 3]);
          expect(_loaded(store).pending, isEmpty);
        });
      }

      test('a programme not in the list: the server is still asked', () async {
        when(() => remote.remove(99)).thenAnswer((_) async {});
        final result = await repository.remove(99);
        expect(result.getRight().toNullable(), RemoveOutcome.removed);
        verify(() => remote.remove(99)).called(1);
        expect(_ids(store), [1, 2, 3]);
      });

      test('a failure after sign-out does not bring the row back', () async {
        final completer = Completer<void>();
        when(() => remote.remove(2)).thenAnswer((_) => completer.future);
        final future = repository.remove(2);

        await store.onSignedOut();
        await loadRows([5]);
        completer.completeError(const NetworkException());
        await future;

        expect(_ids(store), [5]);
      });
    });

    test('a load that resolves after sign-out does not refill the '
        'store', () async {
      final completer = Completer<List<WishlistItemModel>>();
      when(remote.list).thenAnswer((_) => completer.future);
      final future = repository.load();

      await store.onSessionExpired();
      completer.complete([_item(1)]);
      await future;

      expect(repository.current, const SavedIdle());
    });
  });
}
