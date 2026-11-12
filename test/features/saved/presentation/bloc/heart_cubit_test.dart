import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/save_outcome.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/save_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_samples.dart';
import '../../saved_mocks.dart';
import '../../saved_samples.dart';

/// The programme the heart is for: id 23, as P.1 shows it.
final Programme _programme = CatalogueSamples.programme();

void main() {
  late MockLoadSavedUseCase load;
  late MockWatchSavedUseCase watch;
  late MockSaveProgrammeUseCase save;
  late MockRemoveSavedProgrammeUseCase remove;
  late StreamController<SavedState> changes;
  late SavedState current;
  late HeartCubit cubit;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const LoadSavedParams());
    registerFallbackValue(SaveProgrammeParams(SavedSamples.row(1)));
  });

  setUp(() {
    load = MockLoadSavedUseCase();
    watch = MockWatchSavedUseCase();
    save = MockSaveProgrammeUseCase();
    remove = MockRemoveSavedProgrammeUseCase();
    changes = StreamController<SavedState>.broadcast(sync: true);
    current = const SavedIdle();
    when(() => watch.current).thenAnswer((_) => current);
    when(() => watch(any())).thenAnswer((_) => changes.stream);
    when(() => load(any())).thenAnswer((_) async => const Right([]));
  });

  tearDown(() async {
    await cubit.close();
    await changes.close();
  });

  HeartCubit make() => cubit = HeartCubit(
    programmeId: _programme.id,
    loadSaved: load,
    watchSaved: watch,
    saveProgramme: save,
    removeSaved: remove,
  );

  /// The list changes under the cubit, as the store does.
  void listChanges(SavedState state) {
    current = state;
    changes.add(state);
  }

  SavedLoaded empty([Set<int> pending = const {}]) =>
      SavedLoaded(const [], pending);

  SavedLoaded holding([Set<int> pending = const {}]) =>
      SavedLoaded([SavedSamples.row(_programme.id)], pending);

  List<HeartState> record() {
    final states = <HeartState>[];
    cubit.stream.listen(states.add);
    return states;
  }

  // The effects the listeners would see: a change of effect, by identity
  // (a state that only keeps the last effect is not a new one).
  List<HeartEffect> effectsOf(List<HeartState> states) {
    final effects = <HeartEffect>[];
    for (final state in states) {
      final effect = state.effect;
      if (effect != null &&
          (effects.isEmpty || !identical(effects.last, effect))) {
        effects.add(effect);
      }
    }
    return effects;
  }

  group('what the heart shows', () {
    test('nothing is known until the list loads: empty and disabled', () {
      for (final state in const [SavedIdle(), SavedLoading()]) {
        current = state;
        expect(make().state, const HeartState());
      }
    });

    test('a loaded list without it: empty and enabled', () {
      current = empty();
      expect(make().state, const HeartState(enabled: true));
    });

    test('a loaded list with it: filled and enabled', () {
      current = holding();
      expect(make().state, const HeartState(saved: true, enabled: true));
    });

    test('a change to it in flight disables the heart; others do not', () {
      current = holding({_programme.id});
      expect(make().state, const HeartState(saved: true));
      current = SavedLoaded([SavedSamples.row(9)], const {9});
      expect(make().state, const HeartState(enabled: true));
    });

    test('a failed load leaves it enabled, so a tap can ask again', () {
      current = const SavedFailed(Failure.network());
      expect(make().state, const HeartState(enabled: true));
    });

    test('it follows the list: loading, loaded, a save, a removal', () async {
      current = const SavedIdle();
      make();
      final states = record();
      listChanges(const SavedLoading());
      listChanges(empty());
      listChanges(holding());
      listChanges(empty());
      await pumpEventQueue();
      expect(states, const [
        HeartState(),
        HeartState(enabled: true),
        HeartState(saved: true, enabled: true),
        HeartState(enabled: true),
      ]);
    });

    test('signing out drops the list: disabled and empty again', () async {
      current = holding();
      make();
      final states = record();
      listChanges(const SavedIdle());
      await pumpEventQueue();
      expect(states, const [HeartState()]);
    });
  });

  group('init', () {
    test('asks for the list once, without forcing a refresh', () async {
      make();
      await cubit.init();
      await pumpEventQueue();
      verify(() => load(const LoadSavedParams())).called(1);
    });

    test('a failed load is not reported: the list state says so', () async {
      when(
        () => load(any()),
      ).thenAnswer((_) async => const Left(Failure.network()));
      make();
      final states = record();
      await cubit.init();
      await pumpEventQueue();
      expect(states, isEmpty);
    });
  });

  group('toggle, not saved: saves (F.7)', () {
    setUp(() => current = empty());

    test('F.7 comes at once, before the server answers; no failure '
        'follows', () async {
      final reply = Completer<Either<Failure, SaveOutcome>>();
      when(() => save(any())).thenAnswer((invocation) {
        // The store's optimistic insert, then the wait for the server.
        listChanges(holding({_programme.id}));
        return reply.future;
      });
      make();
      final states = record();

      final toggled = cubit.toggle(_programme);
      await pumpEventQueue();

      expect(states.last.saved, isTrue);
      expect(states.last.enabled, isFalse);
      expect(effectsOf(states), [isA<HeartSaved>()]);

      reply.complete(const Right(SaveOutcome.saved));
      listChanges(holding());
      await toggled;
      await pumpEventQueue();
      expect(effectsOf(states), [isA<HeartSaved>()]);
      expect(
        states.last,
        HeartState(saved: true, enabled: true, effect: states.last.effect),
      );
    });

    test('the new row is built from the programme', () async {
      when(
        () => save(any()),
      ).thenAnswer((_) async => const Right(SaveOutcome.saved));
      make();
      await cubit.toggle(_programme);
      await pumpEventQueue();
      final params =
          verify(() => save(captureAny())).captured.single
              as SaveProgrammeParams;
      expect(params.programme.programmeId, _programme.id);
      expect(params.programme.name, _programme.name);
      expect(params.programme.universityName, _programme.university.name);
      expect(params.at, 0);
    });

    test(
      'offline: only the offline message, never F.7; nothing changed',
      () async {
        when(
          () => save(any()),
        ).thenAnswer((_) async => const Left(Failure.network()));
        make();
        final states = record();
        await cubit.toggle(_programme);
        await pumpEventQueue();
        expect(effectsOf(states), [isA<HeartOffline>()]);
        expect(states.last.saved, isFalse);
      },
    );

    test('a failed save: F.8 for a save, and Retry saves again', () async {
      when(() => save(any())).thenAnswer((_) async {
        listChanges(holding({_programme.id}));
        listChanges(empty());
        return const Left(Failure.server(statusCode: 500));
      });
      make();
      final states = record();
      await cubit.toggle(_programme);
      await pumpEventQueue();

      final effects = effectsOf(states);
      expect(effects, [isA<HeartSaved>(), isA<HeartFailed>()]);
      final failed = effects.last as HeartFailed;
      expect(failed.removing, isFalse);
      expect(states.last, HeartState(enabled: true, effect: failed));

      // Retry: the same save, this time through.
      when(() => save(any())).thenAnswer((_) async {
        listChanges(holding({_programme.id}));
        return const Right(SaveOutcome.saved);
      });
      failed.retry();
      await pumpEventQueue();
      verify(() => save(any())).called(2);
      expect(effectsOf(states).last, isA<HeartSaved>());
    });

    test('two failures in a row are two effects, so both show', () async {
      when(
        () => save(any()),
      ).thenAnswer((_) async => const Left(Failure.timeout()));
      make();
      final states = record();
      await cubit.toggle(_programme);
      await pumpEventQueue();
      await cubit.toggle(_programme);
      await pumpEventQueue();
      final failures = effectsOf(states);
      expect(failures, hasLength(2));
      expect(identical(failures.first, failures.last), isFalse);
    });

    test(
      'the programme left the catalogue: the notice, nothing saved',
      () async {
        when(
          () => save(any()),
        ).thenAnswer((_) async => const Right(SaveOutcome.programmeGone));
        make();
        final states = record();
        await cubit.toggle(_programme);
        await pumpEventQueue();
        final effect = effectsOf(states).single as HeartProgrammeGone;
        expect(effect.name, _programme.name);
      },
    );

    test('an expired session shows nothing: Sign in takes over', () async {
      when(
        () => save(any()),
      ).thenAnswer((_) async => const Left(Failure.unauthorized()));
      make();
      final states = record();
      await cubit.toggle(_programme);
      await pumpEventQueue();
      expect(effectsOf(states), isEmpty);
    });

    test('a second tap while one is under way does nothing', () async {
      final reply = Completer<Either<Failure, SaveOutcome>>();
      when(() => save(any())).thenAnswer((_) => reply.future);
      make();
      final first = cubit.toggle(_programme);
      await cubit.toggle(_programme);
      await pumpEventQueue();
      reply.complete(const Right(SaveOutcome.saved));
      await first;
      verify(() => save(any())).called(1);
    });
  });

  group('toggle, saved: removes', () {
    setUp(() => current = holding());

    test('removes by id and shows nothing (F.1 has the Undo)', () async {
      when(
        () => remove(any()),
      ).thenAnswer((_) async => const Right(RemoveOutcome.removed));
      make();
      final states = record();
      await cubit.toggle(_programme);
      await pumpEventQueue();
      verify(() => remove(_programme.id)).called(1);
      verifyNever(() => save(any()));
      expect(effectsOf(states), isEmpty);
    });

    test(
      'a failed removal: F.8 for a removal, and Retry removes again',
      () async {
        when(
          () => remove(any()),
        ).thenAnswer((_) async => const Left(Failure.unknown()));
        make();
        final states = record();
        await cubit.toggle(_programme);
        await pumpEventQueue();
        final failed = effectsOf(states).single as HeartFailed;
        expect(failed.removing, isTrue);

        when(
          () => remove(any()),
        ).thenAnswer((_) async => const Right(RemoveOutcome.removed));
        failed.retry();
        await pumpEventQueue();
        verify(() => remove(_programme.id)).called(2);
      },
    );

    test('offline: the offline message and nothing changes', () async {
      when(
        () => remove(any()),
      ).thenAnswer((_) async => const Left(Failure.network()));
      make();
      final states = record();
      await cubit.toggle(_programme);
      await pumpEventQueue();
      expect(effectsOf(states), [isA<HeartOffline>()]);
      expect(states.last.saved, isTrue);
    });
  });

  group('a disabled heart', () {
    for (final (name, state) in [
      ('not loaded', const SavedLoading()),
      ('a change in flight', const SavedLoaded([], {23})),
    ]) {
      test('$name: a tap does nothing', () async {
        current = state;
        make();
        await cubit.toggle(_programme);
        await pumpEventQueue();
        verifyNever(() => save(any()));
        verifyNever(() => remove(any()));
        verifyNever(() => load(any()));
      });
    }
  });

  group('after a failed load', () {
    setUp(() => current = const SavedFailed(Failure.unknown()));

    test('a tap asks for the list again, then saves', () async {
      when(() => load(any())).thenAnswer((_) async {
        listChanges(empty());
        return const Right([]);
      });
      when(
        () => save(any()),
      ).thenAnswer((_) async => const Right(SaveOutcome.saved));
      make();
      await cubit.toggle(_programme);
      await pumpEventQueue();
      verify(() => load(const LoadSavedParams())).called(1);
      verify(() => save(any())).called(1);
    });

    test('offline: the offline message, nothing saved', () async {
      when(
        () => load(any()),
      ).thenAnswer((_) async => const Left(Failure.network()));
      make();
      final states = record();
      await cubit.toggle(_programme);
      await pumpEventQueue();
      expect(effectsOf(states), [isA<HeartOffline>()]);
      verifyNever(() => save(any()));
    });

    test('another failure: F.8, and its Retry asks and saves again', () async {
      when(
        () => load(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
      make();
      final states = record();
      await cubit.toggle(_programme);
      await pumpEventQueue();
      final failed = effectsOf(states).single as HeartFailed;

      when(() => load(any())).thenAnswer((_) async {
        listChanges(empty());
        return const Right([]);
      });
      when(
        () => save(any()),
      ).thenAnswer((_) async => const Right(SaveOutcome.saved));
      failed.retry();
      await pumpEventQueue();
      verify(() => save(any())).called(1);
    });
  });

  group('save: the pending save of a guest who signed in (US7 #4)', () {
    test('waits for the list, then saves with F.7', () async {
      current = const SavedIdle();
      final loaded = Completer<Either<Failure, List<Never>>>();
      when(() => load(any())).thenAnswer((_) => loaded.future);
      when(() => save(any())).thenAnswer((_) async {
        listChanges(holding({_programme.id}));
        return const Right(SaveOutcome.saved);
      });
      make();
      final states = record();

      final saving = cubit.save(_programme);
      await pumpEventQueue();
      verifyNever(() => save(any()));

      listChanges(empty());
      loaded.complete(const Right([]));
      await saving;
      verify(() => save(any())).called(1);
      expect(effectsOf(states), [isA<HeartSaved>()]);
    });

    test('a list that already has it: F.7, and no request', () async {
      current = holding();
      make();
      final states = record();
      await cubit.save(_programme);
      await pumpEventQueue();
      verifyNever(() => save(any()));
      expect(effectsOf(states), [isA<HeartSaved>()]);
    });

    test('a failed load: F.8 with a Retry that saves', () async {
      current = const SavedFailed(Failure.unknown());
      when(
        () => load(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
      make();
      final states = record();
      await cubit.save(_programme);
      await pumpEventQueue();
      expect(effectsOf(states).single, isA<HeartFailed>());
      verifyNever(() => save(any()));
    });
  });

  group('close', () {
    test('a reply after the cubit closed changes nothing and throws '
        'nothing', () async {
      current = empty();
      final reply = Completer<Either<Failure, SaveOutcome>>();
      when(() => save(any())).thenAnswer((_) => reply.future);
      make();
      final toggled = cubit.toggle(_programme);
      await cubit.close();
      reply.complete(const Left(Failure.unknown()));
      await toggled;
      expect(cubit.isClosed, isTrue);
    });

    test('the list is no longer followed', () async {
      make();
      await cubit.close();
      expect(changes.hasListener, isFalse);
    });
  });
}
