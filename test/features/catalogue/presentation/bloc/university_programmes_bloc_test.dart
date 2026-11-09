import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_programmes_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

typedef _Reply = Either<Failure, ProgrammePage>;

void main() {
  late MockGetUniversitiesUseCase getUniversities;
  late MockGetUniversityProgrammesUseCase getProgrammes;
  late MockGetExploreOverviewUseCase getOverview;
  late MockGetConnectivityStatusUseCase getConnectivity;

  final apu = CatalogueSamples.university();
  final universities = [apu, CatalogueSamples.university(id: 2, name: 'UCSI')];
  const server = Failure.server(statusCode: 500);

  /// Page [number] of [lastPage] at a level: [count] programmes, with ids
  /// that tell the page apart (page 2's start at 201).
  ProgrammePage page(
    int number, {
    int count = 15,
    int lastPage = 3,
    int total = 40,
  }) => CatalogueSamples.page(
    [
      for (var i = 1; i <= count; i++)
        CatalogueSamples.programme(id: number * 100 + i),
    ],
    page: number,
    lastPage: lastPage,
    total: total,
  );

  Matcher params(int? levelId, int number) => isA<UniversityProgrammesParams>()
      .having((p) => p.universityId, 'universityId', 1)
      .having((p) => p.levelId, 'levelId', levelId)
      .having((p) => p.page, 'page', number);

  void answer(int? levelId, int number, _Reply reply) => when(
    () => getProgrammes(any(that: params(levelId, number))),
  ).thenAnswer((_) async => reply);

  Completer<_Reply> hold(int? levelId, int number) {
    final completer = Completer<_Reply>();
    when(
      () => getProgrammes(any(that: params(levelId, number))),
    ).thenAnswer((_) => completer.future);
    return completer;
  }

  void offline() => when(
    () => getConnectivity(any()),
  ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));

  UniversityProgrammesBloc build() => UniversityProgrammesBloc(
    getUniversities: getUniversities,
    getProgrammes: getProgrammes,
    getOverview: getOverview,
    getConnectivity: getConnectivity,
  );

  /// Waits for every reply already answered.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RefreshParams());
    registerFallbackValue(const UniversityProgrammesParams(universityId: 0));
  });

  setUp(() {
    getUniversities = MockGetUniversitiesUseCase();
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
    for (final number in [1, 2, 3]) {
      answer(6, number, Right(page(number)));
    }
    answer(5, 1, Right(page(1, count: 0, lastPage: 0, total: 0)));
    answer(null, 1, Right(page(1, lastPage: 1, total: 15)));
  });

  group('started', () {
    blocTest<UniversityProgrammesBloc, UniversityProgrammesState>(
      'the header from the cached list, then the first page',
      build: build,
      act: (bloc) => bloc.add(
        const UniversityProgrammesEvent.started(universityId: 1, levelId: 6),
      ),
      expect: () => [
        const UniversityProgrammesState(levelId: 6),
        UniversityProgrammesState(levelId: 6, university: apu),
        UniversityProgrammesState(
          status: CatalogueStatus.success,
          university: apu,
          levelId: 6,
          items: page(1).items,
          page: 1,
          lastPage: 3,
          total: 40,
        ),
      ],
      verify: (_) => verify(
        () => getUniversities(const RefreshParams()),
      ).called(1),
    );

    blocTest<UniversityProgrammesBloc, UniversityProgrammesState>(
      "a level the university doesn't offer gives way to every level "
      '(US4 #4)',
      build: build,
      act: (bloc) => bloc.add(
        const UniversityProgrammesEvent.started(universityId: 1, levelId: 5),
      ),
      skip: 2,
      expect: () => [
        isA<UniversityProgrammesState>()
            .having((s) => s.status, 'status', CatalogueStatus.success)
            .having((s) => s.levelId, 'levelId', isNull)
            .having((s) => s.total, 'total', 15)
            .having((s) => s.hasMore, 'hasMore', isFalse),
      ],
    );

    blocTest<UniversityProgrammesBloc, UniversityProgrammesState>(
      'a null id is not found, with no request',
      build: build,
      act: (bloc) => bloc.add(
        const UniversityProgrammesEvent.started(universityId: null),
      ),
      expect: () => [
        const UniversityProgrammesState(status: CatalogueStatus.notFound),
      ],
      verify: (_) => verifyNever(() => getUniversities(any())),
    );

    blocTest<UniversityProgrammesBloc, UniversityProgrammesState>(
      "an id the catalogue doesn't have is not found",
      build: build,
      act: (bloc) => bloc.add(
        const UniversityProgrammesEvent.started(universityId: 99),
      ),
      skip: 1,
      expect: () => [
        const UniversityProgrammesState(status: CatalogueStatus.notFound),
      ],
    );

    blocTest<UniversityProgrammesBloc, UniversityProgrammesState>(
      'offline with the university cached: the header and P.9',
      setUp: offline,
      build: build,
      act: (bloc) => bloc.add(
        const UniversityProgrammesEvent.started(universityId: 1, levelId: 6),
      ),
      skip: 2,
      expect: () => [
        UniversityProgrammesState(
          status: CatalogueStatus.offline,
          university: apu,
          levelId: 6,
          failure: const Failure.network(),
        ),
      ],
      verify: (_) => verifyNever(() => getProgrammes(any())),
    );

    blocTest<UniversityProgrammesBloc, UniversityProgrammesState>(
      'offline with nothing cached: P.9 with no header',
      setUp: () {
        offline();
        when(
          () => getUniversities(any()),
        ).thenAnswer((_) async => const Left(Failure.timeout()));
      },
      build: build,
      act: (bloc) => bloc.add(
        const UniversityProgrammesEvent.started(universityId: 1),
      ),
      skip: 1,
      expect: () => [
        const UniversityProgrammesState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
      ],
    );

    blocTest<UniversityProgrammesBloc, UniversityProgrammesState>(
      'a failed first page: P.8, and "Try again" keeps the fallback',
      setUp: () => answer(5, 1, const Left(server)),
      build: build,
      act: (bloc) async {
        bloc.add(
          const UniversityProgrammesEvent.started(universityId: 1, levelId: 5),
        );
        await settle();
        expect(bloc.state.status, CatalogueStatus.failure);
        expect(bloc.state.failure, server);
        answer(5, 1, Right(page(1, count: 0, lastPage: 0, total: 0)));
        bloc.add(const UniversityProgrammesEvent.retried());
      },
      skip: 4,
      expect: () => [
        isA<UniversityProgrammesState>()
            .having((s) => s.status, 'status', CatalogueStatus.success)
            .having((s) => s.levelId, 'levelId', isNull),
      ],
    );

    blocTest<UniversityProgrammesBloc, UniversityProgrammesState>(
      'the levels arrive beside the list',
      setUp: () => when(() => getOverview(any())).thenAnswer(
        (_) async => Right(CatalogueSamples.overview()),
      ),
      build: build,
      act: (bloc) => bloc.add(
        const UniversityProgrammesEvent.started(universityId: 1, levelId: 6),
      ),
      verify: (bloc) => expect(bloc.state.levels, [
        CatalogueSamples.diploma,
        CatalogueSamples.bachelor,
      ]),
    );
  });

  group('next page', () {
    Future<UniversityProgrammesBloc> started() async {
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(
        const UniversityProgrammesEvent.started(universityId: 1, levelId: 6),
      );
      await settle();
      return bloc;
    }

    test('three pages to the end, then nothing more is asked for', () async {
      final bloc = await started();
      for (final number in [2, 3]) {
        bloc.add(const UniversityProgrammesEvent.nextPageRequested());
        await settle();
        expect(bloc.state.page, number);
      }
      expect(bloc.state.items, hasLength(45));
      expect(bloc.state.items[15].id, 201);
      expect(bloc.state.hasMore, isFalse);

      bloc.add(const UniversityProgrammesEvent.nextPageRequested());
      await settle();
      verifyNever(() => getProgrammes(any(that: params(6, 4))));
    });

    test('an empty page ends the list and keeps the items', () async {
      answer(6, 2, Right(page(2, count: 0)));
      final bloc = await started();
      bloc.add(const UniversityProgrammesEvent.nextPageRequested());
      await settle();
      expect(bloc.state.items, hasLength(15));
      expect(bloc.state.hasMore, isFalse);
      expect(bloc.state.nextPageStatus, NextPageStatus.idle);
    });

    test('a request while a page loads is dropped', () async {
      final second = hold(6, 2);
      final bloc = await started();
      bloc
        ..add(const UniversityProgrammesEvent.nextPageRequested())
        ..add(const UniversityProgrammesEvent.nextPageRequested());
      await settle();
      expect(bloc.state.nextPageStatus, NextPageStatus.loading);
      second.complete(Right(page(2)));
      await settle();
      verify(() => getProgrammes(any(that: params(6, 2)))).called(1);
      expect(bloc.state.items, hasLength(30));
    });

    test('a failure keeps the items; only "Try again" asks again', () async {
      answer(6, 2, const Left(Failure.timeout()));
      final bloc = await started();
      bloc.add(const UniversityProgrammesEvent.nextPageRequested());
      await settle();
      expect(bloc.state.nextPageStatus, NextPageStatus.failure);
      expect(bloc.state.items, hasLength(15));
      expect(bloc.state.status, CatalogueStatus.success);

      // Scrolling near the end again doesn't retry by itself.
      bloc.add(const UniversityProgrammesEvent.nextPageRequested());
      await settle();
      verify(() => getProgrammes(any(that: params(6, 2)))).called(1);

      answer(6, 2, Right(page(2)));
      bloc.add(const UniversityProgrammesEvent.nextPageRequested(retry: true));
      await settle();
      expect(bloc.state.nextPageStatus, NextPageStatus.idle);
      expect(bloc.state.items, hasLength(30));
    });

    test('a page that arrives after the level changed is dropped', () async {
      final late = hold(6, 2);
      final bloc = await started();
      bloc.add(const UniversityProgrammesEvent.nextPageRequested());
      await settle();
      bloc.add(const UniversityProgrammesEvent.levelChanged(null));
      await settle();
      late.complete(Right(page(2)));
      await settle();
      expect(bloc.state.levelId, isNull);
      expect(bloc.state.items, page(1, lastPage: 1, total: 15).items);
      expect(bloc.state.nextPageStatus, NextPageStatus.idle);
    });
  });

  group('level changed', () {
    Future<UniversityProgrammesBloc> started() async {
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(
        const UniversityProgrammesEvent.started(universityId: 1, levelId: 6),
      );
      await settle();
      return bloc;
    }

    test('resets the list and loads the first page at the level', () async {
      answer(null, 1, Right(page(1, lastPage: 2, total: 20)));
      final bloc = await started();
      bloc.add(const UniversityProgrammesEvent.nextPageRequested());
      await settle();
      final states = <UniversityProgrammesState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(const UniversityProgrammesEvent.levelChanged(null));
      await settle();
      await sub.cancel();
      expect(states.first.status, CatalogueStatus.loading);
      expect(states.first.items, isEmpty);
      expect(bloc.state.page, 1);
      expect(bloc.state.total, 20);
      expect(bloc.state.hasMore, isTrue);
    });

    test('none at the chosen level: P.3, with no fallback', () async {
      final bloc = await started();
      bloc.add(const UniversityProgrammesEvent.levelChanged(5));
      await settle();
      expect(bloc.state.status, CatalogueStatus.empty);
      expect(bloc.state.levelId, 5);
      verifyNever(() => getProgrammes(any(that: params(null, 1))));
    });

    test('the level already shown changes nothing', () async {
      final bloc = await started();
      bloc.add(const UniversityProgrammesEvent.levelChanged(6));
      await settle();
      verify(() => getProgrammes(any(that: params(6, 1)))).called(1);
    });

    test('a slow first page is dropped when another level comes', () async {
      final slow = hold(null, 1);
      final bloc = await started();
      bloc
        ..add(const UniversityProgrammesEvent.levelChanged(null))
        ..add(const UniversityProgrammesEvent.levelChanged(5));
      await settle();
      slow.complete(Right(page(1)));
      await settle();
      expect(bloc.state.levelId, 5);
      expect(bloc.state.status, CatalogueStatus.empty);
    });
  });

  group('refreshed', () {
    Future<UniversityProgrammesBloc> started() async {
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(
        const UniversityProgrammesEvent.started(universityId: 1, levelId: 6),
      );
      await settle();
      bloc.add(const UniversityProgrammesEvent.nextPageRequested());
      await settle();
      expect(bloc.state.items, hasLength(30));
      return bloc;
    }

    test('reloads from the server and starts again at page 1', () async {
      final bloc = await started();
      final done = Completer<void>();
      bloc.add(UniversityProgrammesEvent.refreshed(done: done));
      await done.future;
      verify(
        () => getUniversities(const RefreshParams(refresh: true)),
      ).called(1);
      expect(bloc.state.items, hasLength(15));
      expect(bloc.state.page, 1);
      expect(bloc.state.levelId, 6);
    });

    test('a failure keeps the list and sets refreshFailure', () async {
      final bloc = await started();
      answer(6, 1, const Left(Failure.timeout()));
      final done = Completer<void>();
      bloc.add(UniversityProgrammesEvent.refreshed(done: done));
      await done.future;
      expect(bloc.state.items, hasLength(30));
      expect(bloc.state.status, CatalogueStatus.success);
      expect(bloc.state.refreshFailure, const Failure.timeout());
    });

    test('a failed list keeps the list too', () async {
      final bloc = await started();
      when(
        () => getUniversities(any()),
      ).thenAnswer((_) async => const Left(server));
      final done = Completer<void>();
      bloc.add(UniversityProgrammesEvent.refreshed(done: done));
      await done.future;
      expect(bloc.state.items, hasLength(30));
      expect(bloc.state.refreshFailure, server);
    });

    test('the university gone from the catalogue: not found', () async {
      final bloc = await started();
      when(
        () => getUniversities(any()),
      ).thenAnswer((_) async => Right([universities[1]]));
      final done = Completer<void>();
      bloc.add(UniversityProgrammesEvent.refreshed(done: done));
      await done.future;
      expect(bloc.state.status, CatalogueStatus.notFound);
    });

    test('from P.8 with nothing known, a pull loads it all', () async {
      when(
        () => getUniversities(any()),
      ).thenAnswer((_) async => const Left(server));
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(const UniversityProgrammesEvent.started(universityId: 1));
      await settle();
      expect(bloc.state.status, CatalogueStatus.failure);

      when(
        () => getUniversities(any()),
      ).thenAnswer((_) async => Right(universities));
      final done = Completer<void>();
      bloc.add(UniversityProgrammesEvent.refreshed(done: done));
      await done.future;
      expect(bloc.state.status, CatalogueStatus.success);
      expect(bloc.state.university, apu);
    });
  });
}
