import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

void main() {
  late MockGetExploreOverviewUseCase getOverview;
  late MockGetConnectivityStatusUseCase getConnectivity;
  final overview = CatalogueSamples.overview();
  final fresh = CatalogueSamples.overview(
    universities: [CatalogueSamples.university(id: 9)],
  );
  const server = Failure.server(statusCode: 500);

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RefreshParams());
  });

  setUp(() {
    getOverview = MockGetExploreOverviewUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(() => getOverview(any())).thenAnswer((_) async => Right(overview));
  });

  ExploreCubit build() =>
      ExploreCubit(getOverview: getOverview, getConnectivity: getConnectivity);

  void answer(Either<Failure, ExploreOverview> result, {bool? refresh}) => when(
    () => getOverview(
      refresh == null ? any() : RefreshParams(refresh: refresh),
    ),
  ).thenAnswer((_) async => result);

  void offline() => when(
    () => getConnectivity(any()),
  ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));

  const loaded = ExploreState(status: CatalogueStatus.success);

  test('starts loading, so the placeholders show at once', () {
    expect(build().state, const ExploreState());
    expect(build().state.status, CatalogueStatus.loading);
  });

  group('load', () {
    blocTest<ExploreCubit, ExploreState>(
      'online: the overview, read from the session cache',
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [loaded.copyWith(overview: overview)],
      verify: (_) => verify(() => getOverview(const RefreshParams())).called(1),
    );

    blocTest<ExploreCubit, ExploreState>(
      'offline: the offline state, with no request',
      setUp: offline,
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        const ExploreState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
      ],
      verify: (_) => verifyNever(() => getOverview(any())),
    );

    blocTest<ExploreCubit, ExploreState>(
      'an unreadable connectivity status still asks the server',
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown())),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [loaded.copyWith(overview: overview)],
    );

    blocTest<ExploreCubit, ExploreState>(
      'a network failure shows the offline state',
      setUp: () => answer(const Left(Failure.network())),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        const ExploreState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
      ],
    );

    blocTest<ExploreCubit, ExploreState>(
      'a server failure shows the error state',
      setUp: () => answer(const Left(server)),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        const ExploreState(status: CatalogueStatus.failure, failure: server),
      ],
    );

    blocTest<ExploreCubit, ExploreState>(
      '"Try again" after a failure shows the placeholders, then the content',
      build: build,
      seed: () =>
          const ExploreState(status: CatalogueStatus.failure, failure: server),
      act: (cubit) => cubit.load(),
      expect: () => [
        const ExploreState(),
        loaded.copyWith(overview: overview),
      ],
    );

    test('a second load while the first runs is ignored', () async {
      final pending = Completer<Either<Failure, ExploreOverview>>();
      when(() => getOverview(any())).thenAnswer((_) => pending.future);
      final cubit = build();
      final first = cubit.load();
      final second = cubit.load();
      final pull = cubit.refresh();
      pending.complete(Right(overview));
      await Future.wait([first, second, pull]);
      expect(cubit.state, loaded.copyWith(overview: overview));
      verify(() => getOverview(any())).called(1);
      verify(() => getConnectivity(any())).called(1);
      await cubit.close();
    });

    test('a load ending after close emits nothing', () async {
      final pending = Completer<Either<Failure, ExploreOverview>>();
      when(() => getOverview(any())).thenAnswer((_) => pending.future);
      final cubit = build();
      final load = cubit.load();
      await cubit.close();
      pending.complete(Right(overview));
      await expectLater(load, completes);
    });
  });

  group('refresh', () {
    final shown = loaded.copyWith(overview: overview);

    blocTest<ExploreCubit, ExploreState>(
      'success: replaces the content, bypassing the cache',
      setUp: () => answer(Right(fresh), refresh: true),
      build: build,
      seed: () => shown,
      act: (cubit) => cubit.refresh(),
      expect: () => [loaded.copyWith(overview: fresh)],
      verify: (_) => verify(
        () => getOverview(const RefreshParams(refresh: true)),
      ).called(1),
    );

    blocTest<ExploreCubit, ExploreState>(
      'failure: the content stays, with the failure beside it',
      setUp: () => answer(const Left(server), refresh: true),
      build: build,
      seed: () => shown,
      act: (cubit) => cubit.refresh(),
      expect: () => [shown.copyWith(refreshFailure: server)],
    );

    blocTest<ExploreCubit, ExploreState>(
      'offline: the content stays, with a network failure beside it',
      setUp: offline,
      build: build,
      seed: () => shown,
      act: (cubit) => cubit.refresh(),
      expect: () => [shown.copyWith(refreshFailure: const Failure.network())],
      verify: (_) => verifyNever(() => getOverview(any())),
    );

    blocTest<ExploreCubit, ExploreState>(
      'a later success clears the earlier pull failure',
      setUp: () => answer(Right(fresh), refresh: true),
      build: build,
      seed: () => shown.copyWith(refreshFailure: server),
      act: (cubit) => cubit.refresh(),
      expect: () => [loaded.copyWith(overview: fresh)],
    );

    blocTest<ExploreCubit, ExploreState>(
      'from the offline state: reloads in place, without placeholders',
      setUp: () => answer(Right(overview), refresh: true),
      build: build,
      seed: () => const ExploreState(
        status: CatalogueStatus.offline,
        failure: Failure.network(),
      ),
      act: (cubit) => cubit.refresh(),
      expect: () => [loaded.copyWith(overview: overview)],
    );

    blocTest<ExploreCubit, ExploreState>(
      'from the error state, failing again: the error state stays',
      setUp: () => answer(const Left(Failure.timeout()), refresh: true),
      build: build,
      seed: () =>
          const ExploreState(status: CatalogueStatus.failure, failure: server),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        const ExploreState(
          status: CatalogueStatus.failure,
          failure: Failure.timeout(),
        ),
      ],
    );

    test('the future ends only when the reload does', () async {
      final cubit = build();
      await cubit.load();
      expect(cubit.state, shown);
      final pending = Completer<Either<Failure, ExploreOverview>>();
      when(() => getOverview(any())).thenAnswer((_) => pending.future);
      var done = false;
      unawaited(cubit.refresh().then((_) => done = true));
      await pumpEventQueue();
      expect(done, isFalse);
      pending.complete(Right(fresh));
      await pumpEventQueue();
      expect(done, isTrue);
      await cubit.close();
    });
  });

  group('level (US3, FR-010 – FR-014)', () {
    final success = ExploreState(
      status: CatalogueStatus.success,
      overview: overview,
    );

    blocTest<ExploreCubit, ExploreState>(
      'selectLevel changes only the level; the count follows it',
      build: build,
      seed: () => success,
      act: (cubit) => cubit
        ..selectLevel(6)
        ..selectLevel(5)
        ..selectLevel(null),
      expect: () => [
        success.copyWith(levelId: 6),
        success.copyWith(levelId: 5),
        success,
      ],
      verify: (cubit) {
        expect(overview.programmeCountFor(6), 400);
        expect(overview.programmeCountFor(null), 2565);
        verifyNever(() => getOverview(any()));
      },
    );

    blocTest<ExploreCubit, ExploreState>(
      'an unknown or hidden level reads as every level',
      build: build,
      seed: () => success.copyWith(levelId: 6),
      act: (cubit) => cubit.selectLevel(4),
      expect: () => [success],
    );

    blocTest<ExploreCubit, ExploreState>(
      'with nothing loaded, no level can be chosen',
      build: build,
      act: (cubit) => cubit.selectLevel(6),
      expect: () => <ExploreState>[],
    );

    group(
      "load(levelId:), All fields starting on Explore's level (FR-041)",
      () {
        blocTest<ExploreCubit, ExploreState>(
          'a visible level is chosen with the overview, in one state',
          build: build,
          act: (cubit) => cubit.load(levelId: 6),
          expect: () => [success.copyWith(levelId: 6)],
        );

        blocTest<ExploreCubit, ExploreState>(
          'a hidden or unknown level reads as every level',
          build: build,
          act: (cubit) => cubit.load(levelId: 4),
          expect: () => [success],
        );

        blocTest<ExploreCubit, ExploreState>(
          '"Try again" after a failed first load still starts on it',
          setUp: () => answer(const Left(server)),
          build: build,
          act: (cubit) async {
            await cubit.load(levelId: 6);
            answer(Right(overview));
            await cubit.load();
          },
          expect: () => [
            const ExploreState(
              status: CatalogueStatus.failure,
              failure: server,
            ),
            const ExploreState(),
            success.copyWith(levelId: 6),
          ],
        );

        blocTest<ExploreCubit, ExploreState>(
          'applied once: a later load keeps the level the student chose',
          build: build,
          act: (cubit) async {
            await cubit.load(levelId: 6);
            cubit.selectLevel(null);
            await cubit.load();
          },
          verify: (cubit) => expect(cubit.state.levelId, isNull),
        );
      },
    );

    blocTest<ExploreCubit, ExploreState>(
      "applyReturnedLevel takes U.2's level, or none",
      build: build,
      seed: () => success.copyWith(levelId: 6),
      act: (cubit) => cubit
        ..applyReturnedLevel(5)
        ..applyReturnedLevel(null)
        ..applyReturnedLevel(99),
      expect: () => [success.copyWith(levelId: 5), success],
    );

    blocTest<ExploreCubit, ExploreState>(
      'a pull keeps the level while the catalogue still shows it',
      build: build,
      seed: () => success.copyWith(levelId: 6),
      setUp: () => answer(Right(fresh), refresh: true),
      act: (cubit) => cubit.refresh(),
      expect: () => [success.copyWith(overview: fresh, levelId: 6)],
    );

    blocTest<ExploreCubit, ExploreState>(
      'a pull drops a level the catalogue no longer shows',
      build: build,
      seed: () => success.copyWith(levelId: 6),
      setUp: () => answer(
        Right(
          ExploreOverview(
            universities: overview.universities,
            levels: const [CatalogueSamples.bachelor],
            fields: overview.fields,
            totalProgrammes: 900,
            programmesPerLevel: const {6: 0, 5: 900},
          ),
        ),
        refresh: true,
      ),
      act: (cubit) => cubit.refresh(),
      verify: (cubit) => expect(cubit.state.levelId, isNull),
    );
  });
}
