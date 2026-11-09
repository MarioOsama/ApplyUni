import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_details.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

void main() {
  late MockGetUniversitiesUseCase getUniversities;
  late MockGetUniversityDetailsUseCase getDetails;
  late MockGetUniversityProgrammesUseCase getProgrammes;
  late MockGetExploreOverviewUseCase getOverview;
  late MockGetConnectivityStatusUseCase getConnectivity;

  final apu = CatalogueSamples.university();
  final universities = [apu, CatalogueSamples.university(id: 2, name: 'UCSI')];
  const server = Failure.server(statusCode: 500);

  ProgrammePage page(int count, {int? total}) => CatalogueSamples.page([
    for (var i = 1; i <= count; i++) CatalogueSamples.programme(id: i),
  ], total: total);

  UniversityDetails details(int? startLevelId, {int count = 5}) =>
      UniversityDetails(
        university: apu,
        programmes: page(count),
        startLevelId: startLevelId,
      );

  void answerDetails(Either<Failure, UniversityDetails?> result) => when(
    () => getDetails(any()),
  ).thenAnswer((_) async => result);

  void answerLevel(int? levelId, Either<Failure, ProgrammePage> result) => when(
    () => getProgrammes(
      any(
        that: isA<UniversityProgrammesParams>().having(
          (p) => p.levelId,
          'levelId',
          levelId,
        ),
      ),
    ),
  ).thenAnswer((_) async => result);

  void offline() => when(
    () => getConnectivity(any()),
  ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RefreshParams());
    registerFallbackValue(const UniversityDetailsParams(universityId: 0));
    registerFallbackValue(const UniversityProgrammesParams(universityId: 0));
  });

  setUp(() {
    getUniversities = MockGetUniversitiesUseCase();
    getDetails = MockGetUniversityDetailsUseCase();
    getProgrammes = MockGetUniversityProgrammesUseCase();
    getOverview = MockGetExploreOverviewUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => getUniversities(any()),
    ).thenAnswer((_) async => Right(universities));
    // The levels never arrive unless a test says so, so the states stay
    // in a fixed order.
    when(
      () => getOverview(any()),
    ).thenAnswer((_) => Completer<Either<Failure, ExploreOverview>>().future);
    answerDetails(Right(details(6)));
    answerLevel(6, Right(page(2)));
    answerLevel(5, Right(page(0)));
    answerLevel(null, Right(page(7)));
  });

  UniversityDetailsCubit build() => UniversityDetailsCubit(
    getUniversities: getUniversities,
    getDetails: getDetails,
    getProgrammes: getProgrammes,
    getOverview: getOverview,
    getConnectivity: getConnectivity,
  );

  UniversityDetailsState header({ProgrammesSection? section}) =>
      UniversityDetailsState(
        status: CatalogueStatus.success,
        university: apu,
        section: section ?? const ProgrammesSection(levelId: 6),
      );

  ProgrammesSection loaded(int? levelId, int count, {int? total}) =>
      ProgrammesSection(
        status: CatalogueStatus.success,
        levelId: levelId,
        items: [
          for (var i = 1; i <= count && i <= 3; i++)
            CatalogueSamples.programme(id: i),
        ],
        total: total ?? count,
      );

  test('starts loading, so the placeholders show on the first frame', () {
    expect(build().state.status, CatalogueStatus.loading);
  });

  group('load', () {
    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'a null id is not found (U.10), with no request',
      build: build,
      act: (cubit) => cubit.load(null, 6),
      expect: () => [
        const UniversityDetailsState(status: CatalogueStatus.notFound),
      ],
      verify: (_) => verifyNever(() => getUniversities(any())),
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'the header first, from the cached list, then the first 3 '
      'programmes in place (FR-017)',
      build: build,
      act: (cubit) => cubit.load(1, 6),
      expect: () => [
        const UniversityDetailsState(section: ProgrammesSection(levelId: 6)),
        header(),
        header(section: loaded(6, 5)),
      ],
      verify: (_) {
        verify(() => getUniversities(const RefreshParams())).called(1);
        verify(
          () => getDetails(
            const UniversityDetailsParams(universityId: 1, levelId: 6),
          ),
        ).called(1);
      },
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'nothing at the level passed along: the section starts on every '
      'level (FR-016)',
      setUp: () => answerDetails(Right(details(null, count: 2))),
      build: build,
      act: (cubit) => cubit.load(1, 6),
      skip: 2,
      expect: () => [header(section: loaded(null, 2))],
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'an id missing from the list is not found',
      build: build,
      act: (cubit) => cubit.load(99, null),
      skip: 1,
      expect: () => [
        const UniversityDetailsState(status: CatalogueStatus.notFound),
      ],
      verify: (_) => verifyNever(() => getDetails(any())),
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'a university the details call no longer finds is not found',
      setUp: () => answerDetails(const Right(null)),
      build: build,
      act: (cubit) => cubit.load(1, null),
      skip: 2,
      expect: () => [
        header(
          section: const ProgrammesSection(),
        ).copyWith(status: CatalogueStatus.notFound),
      ],
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'offline with the university cached: the header, and the section '
      'offline without a request',
      setUp: offline,
      build: build,
      act: (cubit) => cubit.load(1, 6),
      skip: 2,
      expect: () => [
        header(
          section: const ProgrammesSection(
            status: CatalogueStatus.offline,
            levelId: 6,
            failure: Failure.network(),
          ),
        ),
      ],
      verify: (_) => verifyNever(() => getDetails(any())),
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'offline with nothing known: the whole screen is offline (U.16)',
      setUp: () {
        offline();
        when(
          () => getUniversities(any()),
        ).thenAnswer((_) async => const Left(server));
      },
      build: build,
      act: (cubit) => cubit.load(1, 6),
      skip: 1,
      expect: () => [
        const UniversityDetailsState(
          status: CatalogueStatus.offline,
          section: ProgrammesSection(levelId: 6),
          failure: Failure.network(),
        ),
      ],
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'the list fails: the error state (U.15)',
      setUp: () => when(
        () => getUniversities(any()),
      ).thenAnswer((_) async => const Left(server)),
      build: build,
      act: (cubit) => cubit.load(1, 6),
      skip: 1,
      expect: () => [
        const UniversityDetailsState(
          status: CatalogueStatus.failure,
          section: ProgrammesSection(levelId: 6),
          failure: server,
        ),
      ],
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'the section fails alone: the header stays',
      setUp: () => answerDetails(const Left(server)),
      build: build,
      act: (cubit) => cubit.load(1, 6),
      skip: 2,
      expect: () => [
        header(
          section: const ProgrammesSection(
            status: CatalogueStatus.failure,
            levelId: 6,
            failure: server,
          ),
        ),
      ],
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'the section loses the connection alone: its offline line',
      setUp: () => answerDetails(const Left(Failure.network())),
      build: build,
      act: (cubit) => cubit.load(1, 6),
      skip: 2,
      expect: () => [
        header(
          section: const ProgrammesSection(
            status: CatalogueStatus.offline,
            levelId: 6,
            failure: Failure.network(),
          ),
        ),
      ],
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'the visible levels arrive beside the rest',
      setUp: () => when(
        () => getOverview(any()),
      ).thenAnswer((_) async => Right(CatalogueSamples.overview())),
      build: build,
      act: (cubit) => cubit.load(1, 6),
      verify: (cubit) => expect(cubit.state.levels, [
        CatalogueSamples.diploma,
        CatalogueSamples.bachelor,
      ]),
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'leaving while it loads emits nothing more',
      setUp: () {
        final reply = Completer<Either<Failure, List<University>>>();
        when(() => getUniversities(any())).thenAnswer((_) => reply.future);
        Future<void>.delayed(
          Duration.zero,
          () => reply.complete(Right(universities)),
        );
      },
      build: build,
      act: (cubit) async {
        unawaited(cubit.load(1, 6));
        await cubit.close();
        await Future<void>.delayed(const Duration(milliseconds: 10));
      },
      expect: () => [
        const UniversityDetailsState(section: ProgrammesSection(levelId: 6)),
      ],
    );
  });

  group('selectLevel', () {
    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'reloads only the section, at the chosen level',
      build: build,
      seed: () => header(section: loaded(6, 5)),
      act: (cubit) async {
        await cubit.load(1, 6);
        await cubit.selectLevel(null);
      },
      skip: 3,
      expect: () => [
        header(section: const ProgrammesSection()),
        header(section: loaded(null, 7)),
      ],
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'a level with none: the section is empty, with no fallback',
      build: build,
      act: (cubit) async {
        await cubit.load(1, 6);
        await cubit.selectLevel(5);
      },
      skip: 4,
      expect: () => [
        header(
          section: const ProgrammesSection(
            status: CatalogueStatus.empty,
            levelId: 5,
          ),
        ),
      ],
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'the level already shown changes nothing',
      build: build,
      act: (cubit) async {
        await cubit.load(1, 6);
        await cubit.selectLevel(6);
      },
      skip: 3,
      expect: () => <UniversityDetailsState>[],
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'the last level chosen wins over a slower older reply',
      build: build,
      act: (cubit) async {
        await cubit.load(1, 6);
        final slow = Completer<Either<Failure, ProgrammePage>>();
        when(
          () => getProgrammes(
            any(
              that: isA<UniversityProgrammesParams>().having(
                (p) => p.levelId,
                'levelId',
                5,
              ),
            ),
          ),
        ).thenAnswer((_) => slow.future);
        unawaited(cubit.selectLevel(5));
        await Future<void>.delayed(Duration.zero);
        await cubit.selectLevel(null);
        slow.complete(Right(page(1)));
        await Future<void>.delayed(Duration.zero);
      },
      verify: (cubit) => expect(cubit.state.section, loaded(null, 7)),
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'a level chosen while the first section loads drops that reply',
      build: build,
      act: (cubit) async {
        final slow = Completer<Either<Failure, UniversityDetails?>>();
        when(() => getDetails(any())).thenAnswer((_) => slow.future);
        unawaited(cubit.load(1, 6));
        await Future<void>.delayed(Duration.zero);
        await cubit.selectLevel(null);
        slow.complete(Right(details(6)));
        await Future<void>.delayed(Duration.zero);
      },
      verify: (cubit) => expect(cubit.state.section, loaded(null, 7)),
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'offline: the section offline, no request',
      build: build,
      act: (cubit) async {
        await cubit.load(1, 6);
        offline();
        await cubit.selectLevel(null);
      },
      skip: 4,
      expect: () => [
        header(
          section: const ProgrammesSection(
            status: CatalogueStatus.offline,
            failure: Failure.network(),
          ),
        ),
      ],
      verify: (_) => verifyNever(() => getProgrammes(any())),
    );
  });

  group('retry', () {
    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'the section never loaded: tries the level passed along again, '
      'with its fallback to every level',
      build: build,
      act: (cubit) async {
        answerDetails(const Left(server));
        await cubit.load(1, 6);
        answerDetails(Right(details(null, count: 2)));
        await cubit.retry();
      },
      skip: 3,
      expect: () => [
        header(),
        header(section: loaded(null, 2)),
      ],
      verify: (_) {
        verify(() => getDetails(any())).called(2);
        verifyNever(() => getProgrammes(any()));
      },
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'after a level change: reloads that level',
      build: build,
      act: (cubit) async {
        await cubit.load(1, 6);
        answerLevel(null, const Left(server));
        await cubit.selectLevel(null);
        answerLevel(null, Right(page(7)));
        await cubit.retry();
      },
      verify: (cubit) {
        expect(cubit.state.section, loaded(null, 7));
        verify(() => getDetails(any())).called(1);
      },
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'the university unknown: the whole screen loads again',
      build: build,
      act: (cubit) async {
        when(
          () => getUniversities(any()),
        ).thenAnswer((_) async => const Left(server));
        await cubit.load(1, 6);
        when(
          () => getUniversities(any()),
        ).thenAnswer((_) async => Right(universities));
        await cubit.retry();
      },
      verify: (cubit) => expect(cubit.state, header(section: loaded(6, 5))),
    );
  });

  group('refresh', () {
    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'reloads the list from the server, then the section in place',
      build: build,
      act: (cubit) async {
        await cubit.load(1, 6);
        answerLevel(6, Right(page(3)));
        await cubit.refresh();
      },
      skip: 3,
      expect: () => [header(section: loaded(6, 3))],
      verify: (_) => verify(
        () => getUniversities(const RefreshParams(refresh: true)),
      ).called(1),
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'a failed list keeps everything, with the error line',
      build: build,
      act: (cubit) async {
        await cubit.load(1, 6);
        when(
          () => getUniversities(const RefreshParams(refresh: true)),
        ).thenAnswer((_) async => const Left(Failure.timeout()));
        await cubit.refresh();
      },
      skip: 3,
      expect: () => [
        header(
          section: loaded(6, 5),
        ).copyWith(refreshFailure: const Failure.timeout()),
      ],
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'a failed section keeps the section shown, with the error line',
      build: build,
      act: (cubit) async {
        await cubit.load(1, 6);
        answerLevel(6, const Left(server));
        await cubit.refresh();
      },
      skip: 3,
      expect: () => [
        header(section: loaded(6, 5)).copyWith(refreshFailure: server),
      ],
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'a university that left the catalogue is not found',
      build: build,
      act: (cubit) async {
        await cubit.load(1, 6);
        when(
          () => getUniversities(const RefreshParams(refresh: true)),
        ).thenAnswer((_) async => Right([universities.last]));
        await cubit.refresh();
      },
      verify: (cubit) => expect(cubit.state.status, CatalogueStatus.notFound),
    );

    blocTest<UniversityDetailsCubit, UniversityDetailsState>(
      'from the error state it loads again',
      build: build,
      act: (cubit) async {
        when(
          () => getUniversities(any()),
        ).thenAnswer((_) async => const Left(server));
        await cubit.load(1, 6);
        when(
          () => getUniversities(any()),
        ).thenAnswer((_) async => Right(universities));
        await cubit.refresh();
      },
      verify: (cubit) => expect(cubit.state, header(section: loaded(6, 5))),
    );
  });
}
