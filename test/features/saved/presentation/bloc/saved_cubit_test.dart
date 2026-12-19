// SavedCubit (F.1 – F.6, FR-021, FR-021a, FR-023; spec 006 T068): the
// shared list's states, pull to refresh, and removal with Undo, driven by a
// stream the test controls the way the store would.
import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/saved/domain/entities/save_outcome.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/save_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../saved_mocks.dart';
import '../../saved_samples.dart';

const Failure _network = Failure.network();
const Failure _server = Failure.server(statusCode: 500);

void main() {
  late MockWatchSavedUseCase watch;
  late MockLoadSavedUseCase load;
  late MockSaveProgrammeUseCase save;
  late MockRemoveSavedProgrammeUseCase remove;
  late StreamController<SavedState> store;
  late SavedState current;

  final one = SavedSamples.row(1, name: 'One');
  final two = SavedSamples.row(2, name: 'Two');
  final three = SavedSamples.row(3, name: 'Three');

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const LoadSavedParams());
    registerFallbackValue(SaveProgrammeParams(SavedSamples.row(9)));
  });

  setUp(() {
    watch = MockWatchSavedUseCase();
    load = MockLoadSavedUseCase();
    save = MockSaveProgrammeUseCase();
    remove = MockRemoveSavedProgrammeUseCase();
    // Synchronous, as the store's own stream is.
    store = StreamController<SavedState>.broadcast(sync: true);
    addTearDown(store.close);
    current = const SavedLoaded([]);
    when(() => watch.current).thenAnswer((_) => current);
    when(() => watch(any())).thenAnswer((_) => store.stream);
    when(() => load(any())).thenAnswer((_) async => const Right([]));
  });

  SavedCubit build() => SavedCubit(
    watchSaved: watch,
    loadSaved: load,
    saveProgramme: save,
    removeSavedProgramme: remove,
  );

  /// What the store does: the list becomes [next], and the stream says so.
  void setList(List<SavedProgramme> next, [Set<int> pending = const {}]) {
    current = SavedLoaded(next, pending);
    store.add(current);
  }

  /// Opens the cubit over [rows] and returns it, closed after the test.
  SavedCubit openWith(List<SavedProgramme> rows) {
    current = SavedLoaded(rows);
    final cubit = build();
    addTearDown(cubit.close);
    return cubit;
  }

  group('the states', () {
    test('start from what the shared list is now', () {
      SavedListStatus statusOf(SavedState saved) {
        current = saved;
        final cubit = build();
        addTearDown(cubit.close);
        return cubit.state.status;
      }

      expect(statusOf(const SavedIdle()), SavedListStatus.loading);
      expect(statusOf(const SavedLoading()), SavedListStatus.loading);
      expect(statusOf(const SavedLoaded([])), SavedListStatus.empty);
      expect(statusOf(SavedLoaded([one])), SavedListStatus.loaded);
      expect(statusOf(const SavedFailed(_network)), SavedListStatus.offline);
      expect(statusOf(const SavedFailed(_server)), SavedListStatus.error);
      // A timeout is an error with Try again, as on the catalogue screens.
      expect(
        statusOf(const SavedFailed(Failure.timeout())),
        SavedListStatus.error,
      );
    });

    blocTest<SavedCubit, SavedListState>(
      'follow the stream: loading, loaded with the list, a row leaving',
      build: () {
        current = const SavedLoading();
        return build();
      },
      act: (_) {
        setList([one, two], {2});
        setList([one]);
        setList([]);
        store.add(const SavedFailed(_server));
      },
      expect: () => [
        SavedListState(
          status: SavedListStatus.loaded,
          programmes: [one, two],
          pending: const {2},
        ),
        SavedListState(status: SavedListStatus.loaded, programmes: [one]),
        const SavedListState(status: SavedListStatus.empty),
        const SavedListState(status: SavedListStatus.error),
      ],
    );

    test('a failed load drops the list and a later list brings it back', () {
      final cubit = openWith([one]);
      store.add(const SavedFailed(_network));
      expect(cubit.state.status, SavedListStatus.offline);
      expect(cubit.state.programmes, isEmpty);
      setList([one, two]);
      expect(cubit.state.status, SavedListStatus.loaded);
      expect(cubit.state.programmes, [one, two]);
    });

    test('signing out under a mounted page: the list goes back to idle, the '
        'cubit shows the placeholders and asks for nothing', () async {
      final cubit = openWith([one, two]);
      clearInteractions(load);

      store.add(const SavedIdle());
      await pumpEventQueue();

      expect(cubit.state.status, SavedListStatus.loading);
      expect(cubit.state.programmes, isEmpty);
      verifyNever(() => load(any()));
      verifyNever(() => remove(any()));
      verifyNever(() => save(any()));
      // A tap that was already on its way does nothing either.
      current = const SavedIdle();
      await cubit.remove(1);
      await cubit.undo(one, 0);
      verifyNever(() => remove(any()));
      verifyNever(() => save(any()));
    });

    test('toString holds counts, not the list', () {
      final cubit = openWith([one, two]);
      expect(cubit.state.toString(), isNot(contains('One')));
      expect(cubit.state.toString(), contains('programmes: 2'));
    });
  });

  group('start and retry', () {
    test('start loads once and follows the result', () async {
      current = const SavedLoading();
      final cubit = build();
      addTearDown(cubit.close);
      when(() => load(any())).thenAnswer((_) async {
        setList([one]);
        return Right([one]);
      });

      await cubit.start();

      verify(() => load(const LoadSavedParams())).called(1);
      expect(cubit.state.status, SavedListStatus.loaded);
    });

    test('retry after an error asks again, without refresh', () async {
      current = const SavedFailed(_server);
      final cubit = build();
      addTearDown(cubit.close);
      when(() => load(any())).thenAnswer((_) async {
        setList([one, two]);
        return Right([one, two]);
      });

      await cubit.retry();

      verify(() => load(const LoadSavedParams())).called(1);
      expect(cubit.state.status, SavedListStatus.loaded);
    });

    test('a load answered from memory still brings the state up to date '
        'when the stream said nothing', () async {
      current = const SavedLoading();
      final cubit = build();
      addTearDown(cubit.close);
      current = SavedLoaded([one]);

      await cubit.start();

      expect(cubit.state.programmes, [one]);
    });
  });

  group('refresh', () {
    test('asks the server again and completes when it answers', () async {
      final cubit = openWith([one]);
      final answer = Completer<Either<Failure, List<SavedProgramme>>>();
      when(() => load(any())).thenAnswer((_) => answer.future);

      var done = false;
      final pull = cubit.refresh().then((_) => done = true);
      await Future<void>.delayed(Duration.zero);
      expect(done, isFalse);

      setList([one, two]);
      answer.complete(Right([one, two]));
      await pull;

      verify(() => load(const LoadSavedParams(refresh: true))).called(1);
      expect(cubit.state.programmes, [one, two]);
      expect(cubit.state.effect, isNull);
    });

    for (final failure in [_network, _server, const Failure.timeout()]) {
      test(
        'failing over a loaded list keeps it and shows ${failure.runtimeType} '
        'as an effect',
        () async {
          final cubit = openWith([one, two]);
          when(() => load(any())).thenAnswer((_) async => Left(failure));

          await cubit.refresh();

          expect(cubit.state.status, SavedListStatus.loaded);
          expect(cubit.state.programmes, [one, two]);
          expect(
            cubit.state.effect,
            isA<SavedRefreshFailedEffect>().having(
              (e) => e.failure,
              'failure',
              failure,
            ),
          );
        },
      );
    }

    test('a 401 shows nothing: the session handler takes over', () async {
      final cubit = openWith([one]);
      when(
        () => load(any()),
      ).thenAnswer((_) async => const Left(Failure.unauthorized()));

      await cubit.refresh();

      expect(cubit.state.effect, isNull);
    });

    test('failing with nothing loaded shows the error state, not a message '
        'on top of it', () async {
      current = const SavedFailed(_server);
      final cubit = build();
      addTearDown(cubit.close);
      when(() => load(any())).thenAnswer((_) async => const Left(_server));

      await cubit.refresh();

      expect(cubit.state.status, SavedListStatus.error);
      expect(cubit.state.effect, isNull);
    });
  });

  group('left the catalogue (FR-034)', () {
    test('a list that lost rows to the catalogue shows one effect with '
        'their names, after the list without them', () async {
      final cubit = openWith([one, two, three]);
      final states = <SavedListState>[];
      cubit.stream.listen(states.add);

      current = SavedLoaded([one], const {}, [two, three]);
      store.add(current);
      await pumpEventQueue();

      expect(states.first.programmes, [one]);
      expect(states.first.effect, isNull);
      expect(states.last.programmes, [one]);
      expect(
        states.last.effect,
        isA<SavedLeftCatalogueEffect>().having(
          (e) => e.names,
          'names',
          ['Two', 'Three'],
        ),
      );
    });

    test('a list that lost none shows no effect', () {
      final cubit = openWith([one, two]);
      setList([one]);
      expect(cubit.state.effect, isNull);
    });

    test('a cubit opened after the load does not replay it', () {
      current = SavedLoaded([one], const {}, [two]);
      final cubit = build();
      addTearDown(cubit.close);
      expect(cubit.state.effect, isNull);
    });
  });

  group('remove', () {
    test('the row goes at once and "Removed" carries it and its index, while '
        'the request is still out', () async {
      final cubit = openWith([one, two, three]);
      final request = Completer<Either<Failure, RemoveOutcome>>();
      when(() => remove(any())).thenAnswer((_) {
        setList([one, three]);
        return request.future;
      });

      final removing = cubit.remove(2);

      expect(cubit.state.programmes, [one, three]);
      expect(
        cubit.state.effect,
        isA<SavedRemovedEffect>()
            .having((e) => e.row, 'row', two)
            .having((e) => e.index, 'index', 1),
      );
      request.complete(const Right(RemoveOutcome.removed));
      await removing;
      // Nothing more to say once the server agrees.
      expect(cubit.state.effect, isA<SavedRemovedEffect>());
      verify(() => remove(2)).called(1);
    });

    test('a request that fails puts the row back and the effect becomes '
        "F.8's, with the programme to retry", () async {
      final cubit = openWith([one, two]);
      when(() => remove(any())).thenAnswer((_) async {
        setList([one]);
        setList([one, two]);
        return const Left(_server);
      });

      await cubit.remove(2);

      expect(cubit.state.programmes, [one, two]);
      expect(
        cubit.state.effect,
        isA<SavedRemoveFailedEffect>().having(
          (e) => e.programmeId,
          'programmeId',
          2,
        ),
      );
    });

    test('a connection that drops mid-request is a failed removal, not '
        '"offline": the row did leave', () async {
      final cubit = openWith([one, two]);
      when(() => remove(any())).thenAnswer((_) async {
        setList([two]);
        setList([one, two]);
        return const Left(_network);
      });

      await cubit.remove(1);

      expect(cubit.state.effect, isA<SavedRemoveFailedEffect>());
    });

    test('offline: the offline effect, and nothing changes (FR-023)', () async {
      final cubit = openWith([one, two]);
      when(() => remove(any())).thenAnswer((_) async => const Left(_network));

      await cubit.remove(1);

      expect(cubit.state.programmes, [one, two]);
      expect(cubit.state.status, SavedListStatus.loaded);
      expect(cubit.state.effect, isA<SavedOfflineEffect>());
    });

    test('two offline taps in a row each get their own effect', () async {
      final cubit = openWith([one]);
      when(() => remove(any())).thenAnswer((_) async => const Left(_network));

      await cubit.remove(1);
      final first = cubit.state.effect;
      await cubit.remove(1);

      expect(cubit.state.effect, isA<SavedOfflineEffect>());
      expect(cubit.state.effect, isNot(same(first)));
    });

    test('a second tap while the first is out removes once', () async {
      final cubit = openWith([one, two]);
      final request = Completer<Either<Failure, RemoveOutcome>>();
      when(() => remove(any())).thenAnswer((_) => request.future);

      final first = cubit.remove(1);
      final second = cubit.remove(1);
      request.complete(const Right(RemoveOutcome.removed));
      await Future.wait([first, second]);

      verify(() => remove(1)).called(1);
    });

    test('a programme that is not in the list, one with a write in flight, '
        'and a list that is not loaded are ignored', () async {
      final cubit = openWith([one]);
      await cubit.remove(99);
      setList([one], {1});
      await cubit.remove(1);
      store.add(const SavedFailed(_server));
      await cubit.remove(1);

      verifyNever(() => remove(any()));
    });
  });

  group('undo', () {
    Future<SavedCubit> afterRemoving() async {
      final cubit = openWith([one, two, three]);
      when(() => remove(any())).thenAnswer((_) async {
        setList([one, three]);
        return const Right(RemoveOutcome.removed);
      });
      await cubit.remove(2);
      return cubit;
    }

    test('saves the row again at its old index', () async {
      final cubit = await afterRemoving();
      when(() => save(any())).thenAnswer((_) async {
        setList([one, two, three]);
        return const Right(SaveOutcome.saved);
      });

      await cubit.undo(two, 1);

      verify(() => save(SaveProgrammeParams(two, at: 1))).called(1);
      expect(cubit.state.programmes, [one, two, three]);
    });

    test('a programme that left the catalogue says so', () async {
      final cubit = await afterRemoving();
      when(
        () => save(any()),
      ).thenAnswer((_) async => const Right(SaveOutcome.programmeGone));

      await cubit.undo(two, 1);

      expect(
        cubit.state.effect,
        isA<SavedProgrammeGoneEffect>().having((e) => e.name, 'name', 'Two'),
      );
    });

    test('offline: the offline effect', () async {
      final cubit = await afterRemoving();
      when(() => save(any())).thenAnswer((_) async => const Left(_network));

      await cubit.undo(two, 1);

      expect(cubit.state.effect, isA<SavedOfflineEffect>());
      expect(cubit.state.programmes, [one, three]);
    });

    test("any other failure shows F.8's text with the row to retry", () async {
      final cubit = await afterRemoving();
      when(() => save(any())).thenAnswer((_) async {
        setList([one, two, three]);
        setList([one, three]);
        return const Left(_server);
      });

      await cubit.undo(two, 1);

      expect(
        cubit.state.effect,
        isA<SavedSaveFailedEffect>()
            .having((e) => e.row, 'row', two)
            .having((e) => e.index, 'index', 1),
      );
    });

    test(
      'waits for a removal still out, so its add cannot overtake it',
      () async {
        final cubit = openWith([one, two]);
        final request = Completer<Either<Failure, RemoveOutcome>>();
        when(() => remove(any())).thenAnswer((_) {
          setList([one]);
          return request.future;
        });
        when(() => save(any())).thenAnswer((_) async {
          setList([one, two]);
          return const Right(SaveOutcome.saved);
        });

        final removing = cubit.remove(2);
        final undoing = cubit.undo(two, 1);
        await Future<void>.delayed(Duration.zero);
        verifyNever(() => save(any()));

        request.complete(const Right(RemoveOutcome.removed));
        await Future.wait([removing, undoing]);

        verify(() => save(SaveProgrammeParams(two, at: 1))).called(1);
        expect(cubit.state.programmes, [one, two]);
      },
    );

    test(
      'does nothing when the removal failed: the row is already back',
      () async {
        final cubit = openWith([one, two]);
        final request = Completer<Either<Failure, RemoveOutcome>>();
        when(() => remove(any())).thenAnswer((_) {
          setList([one]);
          return request.future;
        });

        final removing = cubit.remove(2);
        final undoing = cubit.undo(two, 1);
        setList([one, two]);
        request.complete(const Left(_server));
        await Future.wait([removing, undoing]);

        verifyNever(() => save(any()));
        expect(cubit.state.effect, isA<SavedRemoveFailedEffect>());
      },
    );

    test('a second Undo while the first is out saves once', () async {
      final cubit = await afterRemoving();
      final request = Completer<Either<Failure, SaveOutcome>>();
      when(() => save(any())).thenAnswer((_) => request.future);

      final first = cubit.undo(two, 1);
      final second = cubit.undo(two, 1);
      request.complete(const Right(SaveOutcome.saved));
      await Future.wait([first, second]);

      verify(() => save(any())).called(1);
    });
  });

  group('pick mode (F.2)', () {
    final four = SavedSamples.row(4, name: 'Four');

    SavedCubit picking(List<SavedProgramme> rows) {
      final cubit = openWith(rows)..startPicking();
      return cubit;
    }

    test('starts with nothing ticked, and only over two or more', () {
      final alone = openWith([one])..startPicking();
      expect(alone.state.picking, isFalse);

      final cubit = openWith([one, two])..startPicking();
      expect(cubit.state.picking, isTrue);
      expect(cubit.state.picked, isEmpty);
    });

    test('is not started from the placeholders, an error or an empty list', () {
      current = const SavedLoading();
      final loading = build()..startPicking();
      addTearDown(loading.close);
      expect(loading.state.picking, isFalse);

      current = const SavedFailed(_server);
      final failed = build()..startPicking();
      addTearDown(failed.close);
      expect(failed.state.picking, isFalse);
    });

    test('ticks come in tick order, and a second tap unticks', () {
      final cubit = picking([one, two, three])
        ..togglePick(3)
        ..togglePick(1)
        ..togglePick(2);
      expect(cubit.state.picked, [3, 1, 2]);

      cubit.togglePick(1);
      expect(cubit.state.picked, [3, 2]);
      cubit.togglePick(1);
      expect(cubit.state.picked, [3, 2, 1]);
    });

    test('a fourth tick is refused until one is unticked', () {
      final cubit = picking([one, two, three, four])
        ..togglePick(1)
        ..togglePick(2)
        ..togglePick(3)
        ..togglePick(4);
      expect(cubit.state.picked, [1, 2, 3]);

      cubit
        ..togglePick(2)
        ..togglePick(4);
      expect(cubit.state.picked, [1, 3, 4]);
    });

    test('a programme that is not in the list cannot be ticked', () {
      final cubit = picking([one, two])..togglePick(99);
      expect(cubit.state.picked, isEmpty);
    });

    test('nothing is ticked outside pick mode', () {
      final cubit = openWith([one, two])..togglePick(1);
      expect(cubit.state.picked, isEmpty);
    });

    test('cancel leaves pick mode and forgets the ticks', () {
      final cubit = picking([one, two])
        ..togglePick(1)
        ..cancelPicking();
      expect(cubit.state.picking, isFalse);
      expect(cubit.state.picked, isEmpty);

      cubit.startPicking();
      expect(cubit.state.picked, isEmpty);
    });

    test('a list that changes drops the ticks that left it', () {
      final cubit = picking([one, two, three])
        ..togglePick(1)
        ..togglePick(2)
        ..togglePick(3);
      setList([three, two]);
      expect(cubit.state.picking, isTrue);
      expect(cubit.state.picked, [2, 3]);
    });

    test('fewer than two programmes end pick mode', () {
      final cubit = picking([one, two, three])..togglePick(1);
      setList([three]);
      expect(cubit.state.picking, isFalse);
      expect(cubit.state.picked, isEmpty);
      // A new list does not bring it back.
      setList([one, two, three]);
      expect(cubit.state.picking, isFalse);
    });

    test('a wiped list (sign-out) or a failed one ends pick mode', () {
      final wiped = picking([one, two])..togglePick(1);
      store.add(const SavedIdle());
      expect(wiped.state.picking, isFalse);
      expect(wiped.state.picked, isEmpty);

      current = SavedLoaded([one, two]);
      final failed = build()..startPicking();
      addTearDown(failed.close);
      store.add(const SavedFailed(_server));
      expect(failed.state.picking, isFalse);
    });

    group('compare', () {
      test('hands over the ticked programmes in tick order and leaves '
          'pick mode on true', () async {
        final cubit = picking([one, two, three])
          ..togglePick(3)
          ..togglePick(1);
        List<SavedProgramme>? seen;

        await cubit.compare((picked) async {
          seen = picked;
          return true;
        });

        expect(seen, [three, one]);
        expect(cubit.state.picking, isFalse);
        expect(cubit.state.picked, isEmpty);
        expect(cubit.state.comparing, isFalse);
      });

      test('keeps pick mode and the ticks on false', () async {
        final cubit = picking([one, two, three])
          ..togglePick(2)
          ..togglePick(3);

        await cubit.compare((_) async => false);

        expect(cubit.state.picking, isTrue);
        expect(cubit.state.picked, [2, 3]);
        expect(cubit.state.comparing, isFalse);
      });

      test('keeps pick mode when the hand-off throws', () async {
        final cubit = picking([one, two])
          ..togglePick(1)
          ..togglePick(2);

        await expectLater(
          cubit.compare((_) => Future<bool>.error(StateError('x'))),
          throwsStateError,
        );

        expect(cubit.state.picking, isTrue);
        expect(cubit.state.comparing, isFalse);
      });

      test('needs two ticks', () async {
        final cubit = picking([one, two])..togglePick(1);
        var calls = 0;
        await cubit.compare((_) async => ++calls > 0);
        expect(calls, 0);
        expect(cubit.state.comparing, isFalse);
      });

      test(
        'is comparing while it runs, and a second call does nothing',
        () async {
          final cubit = picking([one, two])
            ..togglePick(1)
            ..togglePick(2);
          final answer = Completer<bool>();
          var calls = 0;
          Future<bool> handOff(List<SavedProgramme> _) {
            calls++;
            return answer.future;
          }

          final first = cubit.compare(handOff);
          final second = cubit.compare(handOff);
          expect(cubit.state.comparing, isTrue);

          // Nothing moves meanwhile.
          cubit
            ..togglePick(1)
            ..cancelPicking();
          expect(cubit.state.picked, [1, 2]);
          expect(cubit.state.picking, isTrue);

          answer.complete(true);
          await Future.wait([first, second]);
          expect(calls, 1);
          expect(cubit.state.picking, isFalse);
        },
      );

      test('a list that shrank meanwhile does not hand over a programme '
          'that left', () async {
        final cubit = picking([one, two, three])
          ..togglePick(1)
          ..togglePick(2)
          ..togglePick(3);
        setList([one, two]);
        List<SavedProgramme>? seen;

        await cubit.compare((picked) async {
          seen = picked;
          return false;
        });

        expect(seen, [one, two]);
      });

      test('closing while it runs emits nothing more', () async {
        final cubit = picking([one, two])
          ..togglePick(1)
          ..togglePick(2);
        final answer = Completer<bool>();
        final running = cubit.compare((_) => answer.future);

        await cubit.close();
        answer.complete(true);

        await expectLater(running, completes);
      });
    });
  });

  test('closing stops listening: a later change does nothing', () async {
    final cubit = openWith([one]);
    await cubit.close();
    expect(() => setList([one, two]), returnsNormally);
    expect(store.hasListener, isFalse);
  });
}
