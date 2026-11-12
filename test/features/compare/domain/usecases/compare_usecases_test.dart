import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/data/repositories/comparison_repository_impl.dart';
import 'package:apply_uni_app/features/compare/domain/entities/add_to_comparison_result.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison_pick.dart';
import 'package:apply_uni_app/features/compare/domain/entities/replace_outcome.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/add_to_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/replace_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/update_compared_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_mocks.dart';
import '../../../catalogue/catalogue_samples.dart';
import '../../compare_mocks.dart';
import '../../compare_samples.dart';

List<int> _ids(Comparison c) => c.entries.map((e) => e.id).toList();

void main() {
  late ComparisonStore store;
  late ComparisonRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(const ProgrammeParams(programmeId: 0));
    registerFallbackValue(CompareSamples.entry(0));
  });

  setUp(() {
    store = ComparisonStore();
    repository = ComparisonRepositoryImpl(store);
  });

  group('AddToComparisonUseCase', () {
    test('adds the programme with no logo and answers the result', () async {
      final add = AddToComparisonUseCase(repository);
      final programme = CatalogueSamples.programme(id: 5);

      expect(
        await add(programme),
        const Right<Failure, AddToComparisonResult>(
          AddToComparisonResult.added,
        ),
      );
      expect(store.current.entries.single.programme, programme);
      expect(store.current.entries.single.logoUrl, isNull);
      expect(
        await add(programme),
        const Right<Failure, AddToComparisonResult>(
          AddToComparisonResult.alreadyIn,
        ),
      );
    });

    test('answers full at three', () async {
      store.set(CompareSamples.comparison([1, 2, 3]));
      final result = await AddToComparisonUseCase(repository)(
        CatalogueSamples.programme(id: 4),
      );
      expect(
        result,
        const Right<Failure, AddToComparisonResult>(
          AddToComparisonResult.full,
        ),
      );
      expect(_ids(store.current), [1, 2, 3]);
    });

    test('goes through the repository contract', () async {
      final mock = MockComparisonRepository();
      when(() => mock.add(any())).thenReturn(AddToComparisonResult.added);
      await AddToComparisonUseCase(mock)(CatalogueSamples.programme(id: 5));
      verify(() => mock.add(CompareSamples.entry(5))).called(1);
    });
  });

  test('RemoveFromComparisonUseCase removes by programme id', () async {
    store.set(CompareSamples.comparison([1, 2]));
    final result = await RemoveFromComparisonUseCase(repository)(1);
    expect(result, const Right<Failure, Unit>(unit));
    expect(_ids(store.current), [2]);
  });

  test('UpdateComparedProgrammeUseCase swaps in the refreshed entry', () async {
    store.set(CompareSamples.comparison([1, 2]));
    final result = await UpdateComparedProgrammeUseCase(repository)(
      CompareSamples.entry(2, logoUrl: CompareSamples.logo),
    );
    expect(result, const Right<Failure, Unit>(unit));
    expect(store.current.entries[1].logoUrl, CompareSamples.logo);
    expect(_ids(store.current), [1, 2]);
  });

  test('WatchComparisonUseCase gives the comparison now and each change', () {
    final watch = WatchComparisonUseCase(repository);
    expect(watch.current, Comparison.empty);

    final seen = <Comparison>[];
    watch(const NoParams()).listen(seen.add);
    store.set(CompareSamples.comparison([1]));

    expect(watch.current, CompareSamples.comparison([1]));
    expect(seen, [
      CompareSamples.comparison([1]),
    ]);
  });

  group('ReplaceComparisonUseCase', () {
    late MockGetProgrammeUseCase getProgramme;
    late ReplaceComparisonUseCase replace;

    setUp(() {
      getProgramme = MockGetProgrammeUseCase();
      replace = ReplaceComparisonUseCase(repository, getProgramme);
    });

    void found(int id, {bool listed = true}) =>
        when(() => getProgramme(ProgrammeParams(programmeId: id))).thenAnswer(
          (_) async => Right(
            ProgrammeFound(
              CatalogueSamples.programme(id: id),
              listed
                  ? University(
                      id: 1,
                      name: 'APU',
                      logoUrl: CompareSamples.logo,
                    )
                  : null,
            ),
          ),
        );

    void answer(int id, Either<Failure, ProgrammeLookup> result) => when(
      () => getProgramme(ProgrammeParams(programmeId: id)),
    ).thenAnswer((_) async => result);

    List<ComparisonPick> picks(List<int> ids) => [
      for (final id in ids) ComparisonPick(id, 'Programme $id'),
    ];

    test(
      'all found: replaced in pick order, with the logos, cache first',
      () async {
        store.set(CompareSamples.comparison([90]));
        found(7);
        found(3, listed: false);

        final result = await replace(ReplaceComparisonParams(picks([7, 3])));

        expect(
          result,
          const Right<Failure, ReplaceOutcome>(
            ReplaceOutcome(count: 2, goneNames: []),
          ),
        );
        expect(_ids(store.current), [7, 3]);
        expect(store.current.entries[0].logoUrl, CompareSamples.logo);
        expect(store.current.entries[1].logoUrl, isNull);
        // The default params: no refresh, so the cache is read first.
        verify(
          () => getProgramme(const ProgrammeParams(programmeId: 7)),
        ).called(1);
      },
    );

    test('order follows the picks, not the order the answers arrive', () async {
      found(7);
      found(3);
      await replace(ReplaceComparisonParams(picks([3, 7])));
      expect(_ids(store.current), [3, 7]);
    });

    test('a pick the catalogue lost is skipped and named', () async {
      found(7);
      answer(3, const Right(ProgrammeNotFound()));
      found(5);

      final result = await replace(ReplaceComparisonParams(picks([7, 3, 5])));

      expect(
        result,
        const Right<Failure, ReplaceOutcome>(
          ReplaceOutcome(count: 2, goneNames: ['Programme 3']),
        ),
      );
      expect(_ids(store.current), [7, 5]);
    });

    test('every pick gone: an empty comparison, every name returned', () async {
      store.set(CompareSamples.comparison([90]));
      answer(1, const Right(ProgrammeNotFound()));
      answer(2, const Right(ProgrammeNotFound()));

      final result = await replace(ReplaceComparisonParams(picks([1, 2])));

      expect(
        result,
        const Right<Failure, ReplaceOutcome>(
          ReplaceOutcome(count: 0, goneNames: ['Programme 1', 'Programme 2']),
        ),
      );
      expect(store.current.isEmpty, isTrue);
    });

    for (final failure in <Failure>[
      const Failure.network(),
      const Failure.timeout(),
      const Failure.server(statusCode: 500),
    ]) {
      test('a ${failure.runtimeType} on one lookup leaves the comparison '
          'unchanged', () async {
        store.set(CompareSamples.comparison([90, 91]));
        final seen = <Comparison>[];
        store.changes.listen(seen.add);
        found(7);
        answer(3, Left(failure));

        final result = await replace(ReplaceComparisonParams(picks([7, 3])));

        expect(result, Left<Failure, ReplaceOutcome>(failure));
        expect(_ids(store.current), [90, 91]);
        expect(seen, isEmpty);
      });
    }

    test('a failure wins over a not-found', () async {
      store.set(CompareSamples.comparison([90]));
      answer(1, const Right(ProgrammeNotFound()));
      answer(2, const Left(Failure.network()));

      final result = await replace(ReplaceComparisonParams(picks([1, 2])));

      expect(result.isLeft(), isTrue);
      expect(_ids(store.current), [90]);
    });

    test('more than three picks: the first three found are kept', () async {
      [1, 2, 3, 4].forEach(found);

      final result = await replace(
        ReplaceComparisonParams(picks([1, 2, 3, 4])),
      );

      expect(
        result,
        const Right<Failure, ReplaceOutcome>(
          ReplaceOutcome(count: 3, goneNames: []),
        ),
      );
      expect(_ids(store.current), [1, 2, 3]);
    });

    test('looks every pick up at once, not one after another', () async {
      var running = 0;
      var peak = 0;
      for (final id in [1, 2, 3]) {
        when(() => getProgramme(ProgrammeParams(programmeId: id))).thenAnswer(
          (_) async {
            running++;
            if (running > peak) peak = running;
            await Future<void>.delayed(Duration.zero);
            running--;
            return Right(
              ProgrammeFound(CatalogueSamples.programme(id: id), null),
            );
          },
        );
      }

      await replace(ReplaceComparisonParams(picks([1, 2, 3])));

      expect(peak, 3);
    });

    test('no picks: an empty comparison and no lookup', () async {
      store.set(CompareSamples.comparison([90]));
      final result = await replace(const ReplaceComparisonParams([]));
      expect(
        result,
        const Right<Failure, ReplaceOutcome>(
          ReplaceOutcome(count: 0, goneNames: []),
        ),
      );
      expect(store.current.isEmpty, isTrue);
      verifyNever(() => getProgramme(any()));
    });
  });
}
