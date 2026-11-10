import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/field_results_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

void main() {
  late MockGetExploreOverviewUseCase getOverview;
  late MockGetFieldResultsUseCase getFieldResults;
  late MockGetConnectivityStatusUseCase getConnectivity;

  final overview = CatalogueSamples.overview();
  const field = CatalogueSamples.accounting;
  const levels = [CatalogueSamples.diploma, CatalogueSamples.bachelor];
  const server = Failure.server(statusCode: 500);

  FieldResults results(int? levelId, {int groups = 1}) => FieldResults(
    field: field,
    levelId: levelId,
    groups: [
      for (var i = 1; i <= groups; i++)
        UniversityProgrammes(
          university: UniversityRef(id: i, name: 'U$i'),
          listed: CatalogueSamples.university(id: i),
          programmes: [CatalogueSamples.programme(universityId: i)],
        ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RefreshParams());
    registerFallbackValue(const FieldResultsParams(fieldId: 0));
  });

  void answer(int? levelId, Either<Failure, FieldResults?> result) => when(
    () => getFieldResults(
      any(
        that: isA<FieldResultsParams>().having(
          (p) => p.levelId,
          'levelId',
          levelId,
        ),
      ),
    ),
  ).thenAnswer((_) async => result);

  setUp(() {
    getOverview = MockGetExploreOverviewUseCase();
    getFieldResults = MockGetFieldResultsUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(() => getOverview(any())).thenAnswer((_) async => Right(overview));
    answer(null, Right(results(null, groups: 2)));
    answer(6, Right(results(6)));
    answer(5, Right(results(5)));
  });

  FieldResultsCubit build() => FieldResultsCubit(
    getOverview: getOverview,
    getFieldResults: getFieldResults,
    getConnectivity: getConnectivity,
  );

  void offline() => when(
    () => getConnectivity(any()),
  ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));

  const header = FieldResultsState(field: field, levels: levels);

  test('starts loading, so the placeholders show at once', () {
    expect(build().state.status, CatalogueStatus.loading);
  });

  group('load', () {
    blocTest<FieldResultsCubit, FieldResultsState>(
      'the level first, then the header, then the results',
      build: build,
      act: (cubit) => cubit.load(1, 6),
      expect: () => [
        const FieldResultsState(levelId: 6),
        header.copyWith(levelId: 6),
        header.copyWith(
          levelId: 6,
          status: CatalogueStatus.success,
          results: results(6),
        ),
      ],
      verify: (_) {
        verify(
          () =>
              getFieldResults(const FieldResultsParams(fieldId: 1, levelId: 6)),
        ).called(1);
        // The overview comes from the session cache, not a reload.
        verify(() => getOverview(const RefreshParams())).called(1);
      },
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'any department id of the field finds it; its own id is asked for',
      build: build,
      act: (cubit) => cubit.load(173, null),
      verify: (cubit) {
        expect(cubit.state.field, field);
        verify(
          () => getFieldResults(const FieldResultsParams(fieldId: 1)),
        ).called(1);
      },
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'an unknown or hidden level reads as every level',
      build: build,
      act: (cubit) => cubit.load(1, 4),
      verify: (cubit) {
        expect(cubit.state.levelId, isNull);
        expect(cubit.state.results, results(null, groups: 2));
      },
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'no field with the id: not found, without asking for results',
      build: build,
      act: (cubit) => cubit.load(999, 6),
      expect: () => [
        const FieldResultsState(levelId: 6),
        const FieldResultsState(levelId: 6, status: CatalogueStatus.notFound),
      ],
      verify: (_) => verifyNever(() => getFieldResults(any())),
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'the repository not finding it is not found too',
      build: build,
      setUp: () => answer(6, const Right(null)),
      act: (cubit) => cubit.load(1, 6),
      verify: (cubit) => expect(cubit.state.status, CatalogueStatus.notFound),
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'no universities at the level: empty, with the level (U.3)',
      build: build,
      setUp: () => answer(6, Right(results(6, groups: 0))),
      act: (cubit) => cubit.load(1, 6),
      verify: (cubit) {
        expect(cubit.state.status, CatalogueStatus.empty);
        expect(cubit.state.levelId, 6);
      },
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'no programmes at all: empty, with no level',
      build: build,
      setUp: () => answer(null, Right(results(null, groups: 0))),
      act: (cubit) => cubit.load(1, null),
      verify: (cubit) {
        expect(cubit.state.status, CatalogueStatus.empty);
        expect(cubit.state.levelId, isNull);
      },
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'offline: the header from the cached overview, then the offline '
      'state, the level kept and no results request (U.13)',
      build: build,
      setUp: offline,
      act: (cubit) => cubit.load(1, 6),
      expect: () => [
        const FieldResultsState(levelId: 6),
        header.copyWith(levelId: 6),
        header.copyWith(
          levelId: 6,
          status: CatalogueStatus.offline,
          failure: const Failure.network(),
        ),
      ],
      verify: (_) => verifyNever(() => getFieldResults(any())),
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'offline with no overview cached: the offline state, with no header',
      build: build,
      setUp: () {
        offline();
        when(
          () => getOverview(any()),
        ).thenAnswer((_) async => const Left(Failure.network()));
      },
      act: (cubit) => cubit.load(1, 6),
      expect: () => [
        const FieldResultsState(levelId: 6),
        const FieldResultsState(
          levelId: 6,
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
      ],
      verify: (_) => verifyNever(() => getFieldResults(any())),
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'a lost connection on the results is offline too',
      build: build,
      setUp: () => answer(6, const Left(Failure.network())),
      act: (cubit) => cubit.load(1, 6),
      verify: (cubit) => expect(cubit.state.status, CatalogueStatus.offline),
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'a failing results load: the error state, with the header',
      build: build,
      setUp: () => answer(6, const Left(server)),
      act: (cubit) => cubit.load(1, 6),
      expect: () => [
        const FieldResultsState(levelId: 6),
        header.copyWith(levelId: 6),
        header.copyWith(
          levelId: 6,
          status: CatalogueStatus.failure,
          failure: server,
        ),
      ],
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'a failing overview: the error state, with no header',
      build: build,
      setUp: () => when(
        () => getOverview(any()),
      ).thenAnswer((_) async => const Left(server)),
      act: (cubit) => cubit.load(1, 6),
      verify: (cubit) {
        expect(cubit.state.status, CatalogueStatus.failure);
        expect(cubit.state.field, isNull);
        expect(cubit.state.levelId, 6);
      },
    );
  });

  group('selectLevel', () {
    final shown = header.copyWith(
      status: CatalogueStatus.success,
      results: results(null, groups: 2),
      expanded: const {1},
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'loads the field at the level, the cards closed again',
      build: build,
      seed: () => shown,
      act: (cubit) => cubit.selectLevel(6),
      expect: () => [
        header.copyWith(levelId: 6),
        header.copyWith(
          levelId: 6,
          status: CatalogueStatus.success,
          results: results(6),
        ),
      ],
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'the level already shown changes nothing, the open cards stay',
      build: build,
      seed: () => shown,
      act: (cubit) => cubit.selectLevel(null),
      expect: () => <FieldResultsState>[],
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'a hidden level reads as every level',
      build: build,
      seed: () => shown.copyWith(levelId: 6),
      act: (cubit) => cubit.selectLevel(4),
      verify: (cubit) {
        expect(cubit.state.levelId, isNull);
        expect(cubit.state.results, results(null, groups: 2));
      },
    );

    test(
      'the last level chosen wins when an older reply lands later',
      () async {
        final diploma = Completer<Either<Failure, FieldResults?>>();
        when(
          () =>
              getFieldResults(const FieldResultsParams(fieldId: 1, levelId: 6)),
        ).thenAnswer((_) => diploma.future);
        final cubit = build();
        addTearDown(cubit.close);
        await cubit.load(1, null);

        unawaited(cubit.selectLevel(6));
        await cubit.selectLevel(5);
        diploma.complete(Right(results(6)));
        await pumpEventQueue();

        expect(cubit.state.levelId, 5);
        expect(cubit.state.results, results(5));
        expect(cubit.state.status, CatalogueStatus.success);
      },
    );

    test('leaving while it loads still has the route level', () async {
      final pending = Completer<Either<Failure, FieldResults?>>();
      when(() => getFieldResults(any())).thenAnswer((_) => pending.future);
      final cubit = build();
      addTearDown(cubit.close);

      unawaited(cubit.load(1, 6));
      // Before any reply: what U.2 would close with.
      expect(cubit.state.levelId, 6);
      await pumpEventQueue();
      expect(cubit.state.levelId, 6);
      expect(cubit.state.status, CatalogueStatus.loading);
    });
  });

  blocTest<FieldResultsCubit, FieldResultsState>(
    'expand opens a card once',
    build: build,
    seed: () => header.copyWith(status: CatalogueStatus.success),
    act: (cubit) => cubit
      ..expand(1)
      ..expand(2)
      ..expand(1),
    expect: () => [
      header.copyWith(status: CatalogueStatus.success, expanded: {1}),
      header.copyWith(status: CatalogueStatus.success, expanded: {1, 2}),
    ],
  );

  group('retry', () {
    blocTest<FieldResultsCubit, FieldResultsState>(
      'after a failing results load, loads them again',
      build: build,
      seed: () => header.copyWith(
        levelId: 6,
        status: CatalogueStatus.failure,
        failure: server,
      ),
      act: (cubit) => cubit.retry(),
      expect: () => [
        header.copyWith(levelId: 6),
        header.copyWith(
          levelId: 6,
          status: CatalogueStatus.success,
          results: results(6),
        ),
      ],
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'after a failing overview, loads the field again at its level',
      build: build,
      setUp: () {
        var calls = 0;
        when(() => getOverview(any())).thenAnswer(
          (_) async => calls++ == 0 ? const Left(server) : Right(overview),
        );
      },
      act: (cubit) async {
        await cubit.load(1, 6);
        await cubit.retry();
      },
      verify: (cubit) {
        expect(cubit.state.status, CatalogueStatus.success);
        expect(cubit.state.results, results(6));
      },
    );
  });

  group('refresh', () {
    final shown = header.copyWith(
      status: CatalogueStatus.success,
      results: results(null),
      expanded: const {1},
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'reloads from the server; the results replace, the cards stay open',
      build: build,
      seed: () => shown,
      act: (cubit) => cubit.refresh(),
      expect: () => [shown.copyWith(results: results(null, groups: 2))],
      verify: (_) => verify(
        () => getFieldResults(
          const FieldResultsParams(fieldId: 1, refresh: true),
        ),
      ).called(1),
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'a failing pull keeps the results on screen',
      build: build,
      seed: () => shown,
      setUp: () => answer(null, const Left(server)),
      act: (cubit) => cubit.refresh(),
      expect: () => [shown.copyWith(refreshFailure: server)],
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'from the offline state it reloads in place, without placeholders',
      build: build,
      seed: () => header.copyWith(
        status: CatalogueStatus.offline,
        failure: const Failure.network(),
      ),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        header.copyWith(
          status: CatalogueStatus.success,
          results: results(null, groups: 2),
        ),
      ],
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'offline while results show: they stay, with the failure',
      build: build,
      seed: () => shown,
      setUp: offline,
      act: (cubit) => cubit.refresh(),
      expect: () => [shown.copyWith(refreshFailure: const Failure.network())],
    );

    blocTest<FieldResultsCubit, FieldResultsState>(
      'with no header yet, a pull loads the field',
      build: build,
      act: (cubit) async {
        await cubit.load(999, null);
        await cubit.refresh();
      },
      verify: (cubit) => expect(cubit.state.status, CatalogueStatus.notFound),
    );
  });
}
