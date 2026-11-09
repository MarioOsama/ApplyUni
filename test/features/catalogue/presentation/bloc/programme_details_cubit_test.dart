import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

void main() {
  late MockGetProgrammeUseCase getProgramme;
  late MockGetExploreOverviewUseCase getOverview;
  late MockGetConnectivityStatusUseCase getConnectivity;

  final apu = CatalogueSamples.university();
  final programme = CatalogueSamples.programme();
  final unlisted = CatalogueSamples.programme(
    id: 99,
    universityId: 37,
    universityName: 'Unlisted University',
  );
  const server = Failure.server(statusCode: 500);

  // One stub answers every call (overlapping stubs are unreliable): by
  // programme id first, then by whether it is a refresh.
  late Map<int, Future<Either<Failure, ProgrammeLookup>> Function()> byId;
  late Either<Failure, ProgrammeLookup> loadResult;
  late Either<Failure, ProgrammeLookup> refreshResult;

  void answer(Either<Failure, ProgrammeLookup> result, {bool? refresh}) {
    if (refresh ?? false) {
      refreshResult = result;
    } else {
      loadResult = result;
    }
  }

  void offline() => when(
    () => getConnectivity(any()),
  ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RefreshParams());
    registerFallbackValue(const ProgrammeParams(programmeId: 0));
  });

  setUp(() {
    getProgramme = MockGetProgrammeUseCase();
    getOverview = MockGetExploreOverviewUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    // The overview never arrives unless a test says so, so the states stay
    // in a fixed order.
    when(
      () => getOverview(any()),
    ).thenAnswer((_) => Completer<Either<Failure, ExploreOverview>>().future);
    byId = {};
    loadResult = Right(ProgrammeFound(programme, apu));
    refreshResult = loadResult;
    when(() => getProgramme(any())).thenAnswer((invocation) async {
      final params = invocation.positionalArguments.single as ProgrammeParams;
      final override = byId[params.programmeId];
      if (override != null) return override();
      return params.refresh ? refreshResult : loadResult;
    });
  });

  ProgrammeDetailsCubit build() => ProgrammeDetailsCubit(
    getProgramme: getProgramme,
    getOverview: getOverview,
    getConnectivity: getConnectivity,
  );

  final shown = ProgrammeDetailsState(
    status: CatalogueStatus.success,
    programme: programme,
    university: apu,
  );

  test('starts loading, so P.5 shows on the first frame', () {
    expect(build().state.status, CatalogueStatus.loading);
  });

  group('load', () {
    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'a null id is not found, with no request',
      build: build,
      act: (cubit) => cubit.load(null),
      expect: () => [
        const ProgrammeDetailsState(status: CatalogueStatus.notFound),
      ],
      verify: (_) => verifyNever(() => getProgramme(any())),
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'found with a listed university',
      build: build,
      act: (cubit) => cubit.load(23),
      expect: () => [const ProgrammeDetailsState(), shown],
      verify: (_) => verify(
        () => getProgramme(const ProgrammeParams(programmeId: 23)),
      ).called(1),
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'found with an unlisted university: no university',
      build: build,
      setUp: () => answer(Right(ProgrammeFound(unlisted, null))),
      act: (cubit) => cubit.load(99),
      expect: () => [
        const ProgrammeDetailsState(),
        ProgrammeDetailsState(
          status: CatalogueStatus.success,
          programme: unlisted,
        ),
      ],
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'an id the catalogue lacks is not found',
      build: build,
      setUp: () => answer(const Right(ProgrammeNotFound())),
      act: (cubit) => cubit.load(4242),
      expect: () => [
        const ProgrammeDetailsState(),
        const ProgrammeDetailsState(status: CatalogueStatus.notFound),
      ],
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'offline and not cached: the offline state, never not found',
      build: build,
      setUp: () {
        offline();
        answer(const Left(server));
      },
      act: (cubit) => cubit.load(23),
      expect: () => [
        const ProgrammeDetailsState(),
        const ProgrammeDetailsState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
      ],
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'offline but cached: the programme still shows',
      build: build,
      setUp: offline,
      act: (cubit) => cubit.load(23),
      expect: () => [const ProgrammeDetailsState(), shown],
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'a server failure: the error state with its failure',
      build: build,
      setUp: () => answer(const Left(server)),
      act: (cubit) => cubit.load(23),
      expect: () => [
        const ProgrammeDetailsState(),
        const ProgrammeDetailsState(
          status: CatalogueStatus.failure,
          failure: server,
        ),
      ],
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'a lost connection mid-request reads as offline',
      build: build,
      setUp: () => answer(const Left(Failure.network())),
      act: (cubit) => cubit.load(23),
      expect: () => [
        const ProgrammeDetailsState(),
        const ProgrammeDetailsState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
      ],
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'the levels and fields arrive beside the programme',
      build: build,
      setUp: () => when(
        () => getOverview(any()),
      ).thenAnswer((_) async => Right(CatalogueSamples.overview())),
      act: (cubit) => cubit.load(23),
      verify: (cubit) {
        expect(cubit.state.status, CatalogueStatus.success);
        expect(cubit.state.levels, [
          CatalogueSamples.diploma,
          CatalogueSamples.bachelor,
        ]);
        expect(cubit.state.fields, [CatalogueSamples.accounting]);
      },
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'a failed overview changes nothing: the tags fall back',
      build: build,
      setUp: () => when(
        () => getOverview(any()),
      ).thenAnswer((_) async => const Left(server)),
      act: (cubit) => cubit.load(23),
      expect: () => [const ProgrammeDetailsState(), shown],
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'a slower older reply is dropped',
      build: build,
      setUp: () {
        final slow = Completer<Either<Failure, ProgrammeLookup>>();
        byId[1] = () => slow.future;
        byId[23] = () async {
          slow.complete(Right(ProgrammeFound(unlisted, null)));
          return Right(ProgrammeFound(programme, apu));
        };
      },
      act: (cubit) async {
        unawaited(cubit.load(1));
        await cubit.load(23);
        await Future<void>.delayed(Duration.zero);
      },
      verify: (cubit) => expect(cubit.state, shown),
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'leaving while it loads emits nothing more',
      build: build,
      setUp: () {
        final slow = Completer<Either<Failure, ProgrammeLookup>>();
        byId[23] = () => slow.future;
        addTearDown(() => slow.complete(Right(ProgrammeFound(programme, apu))));
      },
      act: (cubit) {
        unawaited(cubit.load(23));
        return cubit.close();
      },
      expect: () => [const ProgrammeDetailsState()],
    );
  });

  group('retry', () {
    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'from the error state it loads again',
      build: build,
      seed: () => const ProgrammeDetailsState(
        status: CatalogueStatus.failure,
        failure: server,
      ),
      act: (cubit) async {
        answer(const Left(server));
        await cubit.load(23);
        answer(Right(ProgrammeFound(programme, apu)));
        await cubit.retry();
      },
      skip: 2,
      expect: () => [const ProgrammeDetailsState(), shown],
    );
  });

  group('refresh', () {
    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'reloads from the server in place',
      build: build,
      setUp: () => answer(
        Right(ProgrammeFound(CatalogueSamples.programme(), apu)),
        refresh: true,
      ),
      act: (cubit) async {
        await cubit.load(23);
        await cubit.refresh();
      },
      skip: 2,
      expect: () => <ProgrammeDetailsState>[],
      verify: (_) => verify(
        () => getProgramme(
          const ProgrammeParams(programmeId: 23, refresh: true),
        ),
      ).called(1),
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'a failure keeps the programme, with the error line',
      build: build,
      setUp: () => answer(const Left(server), refresh: true),
      act: (cubit) async {
        await cubit.load(23);
        await cubit.refresh();
      },
      skip: 2,
      expect: () => [shown.copyWith(refreshFailure: server)],
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'a programme gone from the catalogue: not found',
      build: build,
      setUp: () => answer(const Right(ProgrammeNotFound()), refresh: true),
      act: (cubit) async {
        await cubit.load(23);
        await cubit.refresh();
      },
      skip: 2,
      expect: () => [shown.copyWith(status: CatalogueStatus.notFound)],
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'with nothing shown, a pull loads it all',
      build: build,
      setUp: () => answer(const Left(server)),
      act: (cubit) async {
        await cubit.load(23);
        answer(Right(ProgrammeFound(programme, apu)));
        await cubit.refresh();
      },
      skip: 2,
      expect: () => [const ProgrammeDetailsState(), shown],
    );

    blocTest<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      'a later refresh clears the error line',
      build: build,
      act: (cubit) async {
        await cubit.load(23);
        answer(const Left(server), refresh: true);
        await cubit.refresh();
        answer(Right(ProgrammeFound(programme, apu)), refresh: true);
        await cubit.refresh();
      },
      skip: 3,
      expect: () => [shown],
    );
  });
}
