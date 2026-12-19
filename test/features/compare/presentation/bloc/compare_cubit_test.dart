// CompareCubit (C.1 – C.3, C.6, FR-034; spec 006 T073): the stored
// programmes on the first frame, the background refresh, the notice when
// the catalogue no longer has one, the levels and "Only show differences".
// The first groups run over the real store behind the real compare use
// cases, with only the catalogue mocked; the last one ("emissions") uses
// `bloc_test` over mocked use cases to pin the sequence of states.
import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/data/repositories/comparison_repository_impl.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/update_compared_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_mocks.dart';
import '../../../catalogue/catalogue_samples.dart';
import '../../compare_mocks.dart';
import '../../compare_samples.dart';

const Failure _network = Failure.network();
const Failure _timeout = Failure.timeout();
const Failure _server = Failure.server(statusCode: 500);

void main() {
  late ComparisonStore store;
  late MockGetProgrammeUseCase getProgramme;
  late MockGetExploreOverviewUseCase getOverview;

  setUpAll(() {
    registerFallbackValue(const ProgrammeParams(programmeId: 1));
    registerFallbackValue(const RefreshParams());
  });

  setUp(() {
    store = ComparisonStore();
    getProgramme = MockGetProgrammeUseCase();
    getOverview = MockGetExploreOverviewUseCase();
    when(() => getOverview(any())).thenAnswer(
      (_) async => Right(CatalogueSamples.overview()),
    );
  });

  CompareCubit build() {
    final repository = ComparisonRepositoryImpl(store);
    final cubit = CompareCubit(
      watchComparison: WatchComparisonUseCase(repository),
      removeFromComparison: RemoveFromComparisonUseCase(repository),
      updateComparedProgramme: UpdateComparedProgrammeUseCase(repository),
      getProgramme: getProgramme,
      getOverview: getOverview,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  /// What the catalogue answers for programme [id].
  void answer(int id, Either<Failure, ProgrammeLookup> lookup) {
    when(
      () => getProgramme(ProgrammeParams(programmeId: id, refresh: true)),
    ).thenAnswer((_) async => lookup);
  }

  Either<Failure, ProgrammeLookup> found(
    int id, {
    int levelId = 6,
    bool withUniversity = true,
  }) => Right(
    ProgrammeFound(
      CatalogueSamples.programme(id: id, levelId: levelId),
      withUniversity
          ? University(id: 1, name: 'APU', logoUrl: CompareSamples.logo)
          : null,
    ),
  );

  /// Every effect [cubit] emits from now on: a later state without one
  /// replaces it in `state`, so a test reads them off the stream.
  List<CompareEffect> effectsOf(CompareCubit cubit) {
    final effects = <CompareEffect>[];
    final subscription = cubit.stream.listen((state) {
      final effect = state.effect;
      if (effect != null) effects.add(effect);
    });
    addTearDown(subscription.cancel);
    return effects;
  }

  const Either<Failure, ProgrammeLookup> gone = Right(ProgrammeNotFound());

  group('the first frame', () {
    test('holds the stored programmes before anything loads', () {
      store.set(CompareSamples.comparison([1, 2, 3]));
      final cubit = build();
      expect(cubit.state.entries, CompareSamples.comparison([1, 2, 3]).entries);
      expect(cubit.state.onlyDifferences, isFalse);
      expect(cubit.state.levels, isEmpty);
      expect(cubit.state.effect, isNull);
      expect(cubit.state.needsMore, isFalse);
      verifyZeroInteractions(getProgramme);
    });

    test('an empty or one-programme comparison needs more', () {
      expect(build().state.needsMore, isTrue);
      store.set(CompareSamples.comparison([1]));
      expect(build().state.needsMore, isTrue);
    });

    test('follows the comparison as it changes', () {
      final cubit = build();
      store.set(CompareSamples.comparison([1, 2]));
      expect(cubit.state.entries.map((e) => e.id), [1, 2]);
      store.set(CompareSamples.comparison([2]));
      expect(cubit.state.entries.map((e) => e.id), [2]);
    });

    test('stops following when it is closed', () async {
      final cubit = build();
      await cubit.close();
      expect(() => store.set(CompareSamples.comparison([1])), returnsNormally);
    });
  });

  group('refresh', () {
    test(
      'asks the catalogue again for every programme, not its cache',
      () async {
        store.set(CompareSamples.comparison([1, 2, 3]));
        for (final id in [1, 2, 3]) {
          answer(id, found(id));
        }
        await build().refresh();
        for (final id in [1, 2, 3]) {
          verify(
            () => getProgramme(ProgrammeParams(programmeId: id, refresh: true)),
          ).called(1);
        }
      },
    );

    test('a found programme replaces the stored one, with the logo', () async {
      store.set(CompareSamples.comparison([1, 2]));
      answer(1, found(1, levelId: 5));
      answer(2, found(2));
      final cubit = build();

      await cubit.refresh();

      expect(cubit.state.entries.first.programme.level.id, 5);
      expect(cubit.state.entries.first.logoUrl, CompareSamples.logo);
      expect(store.current.entries.first.programme.level.id, 5);
      expect(cubit.state.effect, isNull);
    });

    test('keeps the old logo when the university is not listed', () async {
      store.set(
        CompareSamples.comparison([1, 2]).update(
          CompareSamples.entry(1, logoUrl: CompareSamples.logo),
        ),
      );
      answer(1, found(1, levelId: 5, withUniversity: false));
      answer(2, found(2, withUniversity: false));
      final cubit = build();

      await cubit.refresh();

      expect(cubit.state.entries.first.programme.level.id, 5);
      expect(cubit.state.entries.first.logoUrl, CompareSamples.logo);
      expect(cubit.state.entries.last.logoUrl, isNull);
    });

    test(
      'a confirmed not-found removes the programme with the notice',
      () async {
        store.set(CompareSamples.comparison([1, 2, 3]));
        answer(1, found(1));
        answer(2, gone);
        answer(3, found(3));
        final cubit = build();
        final effects = effectsOf(cubit);

        await cubit.refresh();
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.entries.map((e) => e.id), [1, 3]);
        expect(store.current.entries.map((e) => e.id), [1, 3]);
        expect(effects, hasLength(1));
        expect(
          effects.single,
          isA<CompareLeftCatalogue>().having(
            (e) => e.name,
            'name',
            'Diploma in Accounting',
          ),
        );
      },
    );

    test('each programme that left has its own notice, in order', () async {
      store.set(CompareSamples.comparison([1, 2, 3]));
      answer(1, gone);
      answer(2, gone);
      answer(3, found(3));
      final cubit = build();
      final effects = effectsOf(cubit);

      await cubit.refresh();
      await Future<void>.delayed(Duration.zero);

      expect(effects, hasLength(2));
      expect(identical(effects.first, effects.last), isFalse);
      expect(cubit.state.entries.map((e) => e.id), [3]);
      expect(cubit.state.needsMore, isTrue);
    });

    for (final failure in [_network, _timeout, _server]) {
      test(
        '${failure.runtimeType} keeps the programme and says nothing',
        () async {
          store.set(CompareSamples.comparison([1, 2]));
          answer(1, Left(failure));
          answer(2, found(2, levelId: 5));
          final cubit = build();

          await cubit.refresh();

          expect(cubit.state.entries.map((e) => e.id), [1, 2]);
          expect(cubit.state.entries.first, CompareSamples.entry(1));
          expect(cubit.state.entries.last.programme.level.id, 5);
          expect(cubit.state.effect, isNull);
        },
      );
    }

    test('a programme the student removed meanwhile gets no notice', () async {
      store.set(CompareSamples.comparison([1, 2]));
      final reply = Completer<Either<Failure, ProgrammeLookup>>();
      when(
        () => getProgramme(
          const ProgrammeParams(programmeId: 1, refresh: true),
        ),
      ).thenAnswer((_) => reply.future);
      answer(2, found(2));
      final cubit = build();

      final refreshing = cubit.refresh();
      await cubit.remove(1);
      reply.complete(gone);
      await refreshing;

      expect(cubit.state.entries.map((e) => e.id), [2]);
      expect(cubit.state.effect, isNull);
    });

    test('a programme removed meanwhile is not brought back', () async {
      store.set(CompareSamples.comparison([1, 2]));
      final reply = Completer<Either<Failure, ProgrammeLookup>>();
      when(
        () => getProgramme(
          const ProgrammeParams(programmeId: 1, refresh: true),
        ),
      ).thenAnswer((_) => reply.future);
      answer(2, found(2));
      final cubit = build();

      final refreshing = cubit.refresh();
      await cubit.remove(1);
      reply.complete(found(1, levelId: 5));
      await refreshing;

      expect(store.current.entries.map((e) => e.id), [2]);
    });

    test('a second call while one runs joins it', () async {
      store.set(CompareSamples.comparison([1, 2]));
      final reply = Completer<Either<Failure, ProgrammeLookup>>();
      when(() => getProgramme(any())).thenAnswer((_) => reply.future);
      final cubit = build();

      final first = cubit.refresh();
      final second = cubit.refresh();
      reply.complete(gone);
      await Future.wait([first, second]);

      // Once per programme, not once per call.
      verify(() => getProgramme(any())).called(2);
    });

    test('with nothing compared it asks for no programme', () async {
      await build().refresh();
      verifyZeroInteractions(getProgramme);
    });

    test('does nothing after the cubit is closed', () async {
      store.set(CompareSamples.comparison([1, 2]));
      final reply = Completer<Either<Failure, ProgrammeLookup>>();
      when(() => getProgramme(any())).thenAnswer((_) => reply.future);
      final cubit = build();

      final refreshing = cubit.refresh();
      await cubit.close();
      reply.complete(gone);
      await refreshing;

      expect(store.current.length, 2);
    });
  });

  group('levels', () {
    test('load with the refresh and name the Level row', () async {
      final cubit = build();
      await cubit.refresh();
      expect(cubit.state.levels, [
        CatalogueSamples.diploma,
        CatalogueSamples.bachelor,
      ]);
      verify(() => getOverview(const RefreshParams())).called(1);
    });

    test('a failure leaves none, and the next refresh asks again', () async {
      when(
        () => getOverview(any()),
      ).thenAnswer((_) async => const Left(_network));
      final cubit = build();
      await cubit.refresh();
      expect(cubit.state.levels, isEmpty);
      expect(cubit.state.effect, isNull);

      when(() => getOverview(any())).thenAnswer(
        (_) async => Right(CatalogueSamples.overview()),
      );
      await cubit.refresh();
      expect(cubit.state.levels, isNotEmpty);
    });

    test('once loaded they are not asked for again', () async {
      final cubit = build();
      await cubit.refresh();
      await cubit.refresh();
      verify(() => getOverview(any())).called(1);
    });

    test('a failing programme lookup does not hold the levels back', () async {
      store.set(CompareSamples.comparison([1, 2]));
      answer(1, const Left(_network));
      answer(2, const Left(_network));
      final cubit = build();
      await cubit.refresh();
      expect(cubit.state.levels, isNotEmpty);
    });
  });

  group('onlyDifferences and remove', () {
    test('the switch toggles and keeps the rest', () {
      store.set(CompareSamples.comparison([1, 2]));
      final cubit = build()..setOnlyDifferences(value: true);
      expect(cubit.state.onlyDifferences, isTrue);
      expect(cubit.state.entries, hasLength(2));
      cubit.setOnlyDifferences(value: false);
      expect(cubit.state.onlyDifferences, isFalse);
    });

    test('setting the value it already has emits nothing', () {
      final cubit = build();
      final states = <CompareState>[];
      final subscription = cubit.stream.listen(states.add);
      addTearDown(subscription.cancel);
      cubit.setOnlyDifferences(value: false);
      expect(states, isEmpty);
    });

    test('remove takes the programme out, with no message', () async {
      store.set(CompareSamples.comparison([1, 2, 3]));
      final cubit = build();
      await cubit.remove(2);
      expect(cubit.state.entries.map((e) => e.id), [1, 3]);
      expect(store.current.entries.map((e) => e.id), [1, 3]);
      expect(cubit.state.effect, isNull);
    });

    test('removing down to one needs more', () async {
      store.set(CompareSamples.comparison([1, 2]));
      final cubit = build();
      await cubit.remove(1);
      expect(cubit.state.needsMore, isTrue);
    });

    test('removing a programme that is not in changes nothing', () async {
      store.set(CompareSamples.comparison([1, 2]));
      final cubit = build();
      await cubit.remove(9);
      expect(cubit.state.entries, hasLength(2));
    });
  });

  test('the state keeps what the lists hold, not their identity', () {
    const a = CompareState();
    const b = CompareState();
    expect(a, b);
    expect(a.copyWith(effect: CompareLeftCatalogue('x')), isNot(a));
    final entry = ComparedProgramme(
      programme: CatalogueSamples.programme(),
    );
    expect(CompareState(entries: [entry]), CompareState(entries: [entry]));
  });

  // The states the page sees, in order, over mocked compare use cases whose
  // remove and update change a comparison the test holds and tell the
  // stream, as the store does.
  group('emissions (bloc_test)', () {
    late MockWatchComparisonUseCase watch;
    late MockRemoveFromComparisonUseCase remove;
    late MockUpdateComparedProgrammeUseCase update;
    late StreamController<Comparison> changes;
    late Comparison current;

    setUpAll(() {
      registerFallbackValue(const NoParams());
      registerFallbackValue(CompareSamples.entry(1));
    });

    setUp(() {
      watch = MockWatchComparisonUseCase();
      remove = MockRemoveFromComparisonUseCase();
      update = MockUpdateComparedProgrammeUseCase();
      // Synchronous, as the store's own stream is.
      changes = StreamController<Comparison>.broadcast(sync: true);
      addTearDown(changes.close);
      current = CompareSamples.comparison([1, 2, 3]);
      when(() => watch.current).thenAnswer((_) => current);
      when(() => watch(any())).thenAnswer((_) => changes.stream);
      when(() => remove(any())).thenAnswer((invocation) async {
        current = current.remove(invocation.positionalArguments.first as int);
        changes.add(current);
        return const Right(unit);
      });
      when(() => update(any())).thenAnswer((invocation) async {
        current = current.update(
          invocation.positionalArguments.first as ComparedProgramme,
        );
        changes.add(current);
        return const Right(unit);
      });
      // No levels, unless a test wants them.
      when(
        () => getOverview(any()),
      ).thenAnswer((_) async => const Left(_network));
    });

    CompareCubit mocked() => CompareCubit(
      watchComparison: watch,
      removeFromComparison: remove,
      updateComparedProgramme: update,
      getProgramme: getProgramme,
      getOverview: getOverview,
    );

    blocTest<CompareCubit, CompareState>(
      'a refresh with one programme gone: the fresher one, the removal, '
      'then the notice',
      setUp: () {
        answer(1, found(1, levelId: 5));
        answer(2, gone);
        answer(3, const Left(_network));
      },
      build: mocked,
      act: (cubit) => cubit.refresh(),
      expect: () => [
        isA<CompareState>()
            .having((s) => s.entries.map((e) => e.id), 'ids', [1, 2, 3])
            .having((s) => s.entries.first.programme.level.id, 'level', 5)
            .having((s) => s.effect, 'effect', isNull),
        isA<CompareState>()
            .having((s) => s.entries.map((e) => e.id), 'ids', [1, 3])
            .having((s) => s.effect, 'effect', isNull),
        isA<CompareState>()
            .having((s) => s.entries.map((e) => e.id), 'ids', [1, 3])
            .having((s) => s.effect, 'effect', isA<CompareLeftCatalogue>()),
      ],
      verify: (_) {
        verify(() => remove(2)).called(1);
        verifyNever(() => remove(1));
        verifyNever(() => remove(3));
      },
    );

    blocTest<CompareCubit, CompareState>(
      'a refresh where every lookup fails emits nothing',
      setUp: () {
        for (final id in [1, 2, 3]) {
          answer(id, const Left(_timeout));
        }
      },
      build: mocked,
      act: (cubit) => cubit.refresh(),
      expect: () => <CompareState>[],
      verify: (_) {
        verifyNever(() => update(any()));
        verifyNever(() => remove(any()));
      },
    );

    blocTest<CompareCubit, CompareState>(
      'the levels arrive as one state',
      setUp: () {
        for (final id in [1, 2, 3]) {
          answer(id, const Left(_network));
        }
        when(() => getOverview(any())).thenAnswer(
          (_) async => Right(CatalogueSamples.overview()),
        );
      },
      build: mocked,
      act: (cubit) => cubit.refresh(),
      expect: () => [
        isA<CompareState>().having(
          (s) => s.levels,
          'levels',
          [CatalogueSamples.diploma, CatalogueSamples.bachelor],
        ),
      ],
    );

    blocTest<CompareCubit, CompareState>(
      'only differences on, then off',
      build: mocked,
      act: (cubit) => cubit
        ..setOnlyDifferences(value: true)
        ..setOnlyDifferences(value: true)
        ..setOnlyDifferences(value: false),
      expect: () => [
        isA<CompareState>().having((s) => s.onlyDifferences, 'on', isTrue),
        isA<CompareState>().having((s) => s.onlyDifferences, 'on', isFalse),
      ],
    );

    blocTest<CompareCubit, CompareState>(
      'a column removed: the state without it, and no effect',
      build: mocked,
      act: (cubit) => cubit.remove(2),
      expect: () => [
        isA<CompareState>()
            .having((s) => s.entries.map((e) => e.id), 'ids', [1, 3])
            .having((s) => s.effect, 'effect', isNull),
      ],
      verify: (_) => verify(() => remove(2)).called(1),
    );

    blocTest<CompareCubit, CompareState>(
      'a change made elsewhere (P.1, Saved) reaches the page',
      build: mocked,
      act: (_) {
        current = CompareSamples.comparison([3]);
        changes.add(current);
      },
      expect: () => [
        isA<CompareState>().having((s) => s.entries.map((e) => e.id), 'ids', [
          3,
        ]),
      ],
    );
  });
}
