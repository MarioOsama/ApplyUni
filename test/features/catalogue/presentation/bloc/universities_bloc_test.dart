import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

void main() {
  late MockGetUniversitiesUseCase getUniversities;
  late MockGetConnectivityStatusUseCase getConnectivity;
  final all = [
    CatalogueSamples.university(),
    CatalogueSamples.university(id: 2, name: 'UCSI'),
  ];
  final fresh = [CatalogueSamples.university(id: 9, name: 'IMU')];
  const server = Failure.server(statusCode: 503);

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RefreshParams());
  });

  setUp(() {
    getUniversities = MockGetUniversitiesUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(() => getUniversities(any())).thenAnswer((_) async => Right(all));
  });

  UniversitiesBloc build() => UniversitiesBloc(
    getUniversities: getUniversities,
    getConnectivity: getConnectivity,
  );

  void answer(Either<Failure, List<University>> result, {bool? refresh}) =>
      when(
        () => getUniversities(
          refresh == null ? any() : RefreshParams(refresh: refresh),
        ),
      ).thenAnswer((_) async => result);

  void offline() => when(
    () => getConnectivity(any()),
  ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));

  UniversitiesState listed(List<University> universities) => UniversitiesState(
    status: CatalogueStatus.success,
    all: universities,
    matches: universities,
  );

  const offlineState = UniversitiesState(
    status: CatalogueStatus.offline,
    failure: Failure.network(),
  );

  test('starts loading, with no query', () {
    final bloc = build();
    expect(bloc.state.status, CatalogueStatus.loading);
    expect(bloc.state.query, isEmpty);
    expect(bloc.state.others, isEmpty);
    unawaited(bloc.close());
  });

  group('Started', () {
    blocTest<UniversitiesBloc, UniversitiesState>(
      'success: every university matches, read from the session cache',
      build: build,
      act: (bloc) => bloc.add(const UniversitiesEvent.started()),
      expect: () => [listed(all)],
      verify: (_) =>
          verify(() => getUniversities(const RefreshParams())).called(1),
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'an empty catalogue is the empty state (U.11)',
      setUp: () => answer(const Right([])),
      build: build,
      act: (bloc) => bloc.add(const UniversitiesEvent.started()),
      expect: () => [const UniversitiesState(status: CatalogueStatus.empty)],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'offline: the offline state, with no request',
      setUp: offline,
      build: build,
      act: (bloc) => bloc.add(const UniversitiesEvent.started()),
      expect: () => [offlineState],
      verify: (_) => verifyNever(() => getUniversities(any())),
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'a network failure shows the offline state',
      setUp: () => answer(const Left(Failure.network())),
      build: build,
      act: (bloc) => bloc.add(const UniversitiesEvent.started()),
      expect: () => [offlineState],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'a server failure shows the error state',
      setUp: () => answer(const Left(server)),
      build: build,
      act: (bloc) => bloc.add(const UniversitiesEvent.started()),
      expect: () => [
        const UniversitiesState(
          status: CatalogueStatus.failure,
          failure: server,
        ),
      ],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      '"Try again" shows the placeholders, then the list',
      build: build,
      seed: () => offlineState,
      act: (bloc) => bloc.add(const UniversitiesEvent.started()),
      expect: () => [const UniversitiesState(), listed(all)],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'a repeat while loading is ignored',
      build: build,
      act: (bloc) => bloc
        ..add(const UniversitiesEvent.started())
        ..add(const UniversitiesEvent.started()),
      expect: () => [listed(all)],
      verify: (_) => verify(() => getUniversities(any())).called(1),
    );
  });

  group('Refreshed', () {
    blocTest<UniversitiesBloc, UniversitiesState>(
      'success: the new list, bypassing the cache',
      setUp: () => answer(Right(fresh), refresh: true),
      build: build,
      seed: () => listed(all),
      act: (bloc) => bloc.add(const UniversitiesEvent.refreshed()),
      expect: () => [listed(fresh)],
      verify: (_) => verify(
        () => getUniversities(const RefreshParams(refresh: true)),
      ).called(1),
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'failure: the list stays, with the failure beside it',
      setUp: () => answer(const Left(server), refresh: true),
      build: build,
      seed: () => listed(all),
      act: (bloc) => bloc.add(const UniversitiesEvent.refreshed()),
      expect: () => [listed(all).copyWith(refreshFailure: server)],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'offline: the list stays, with a network failure beside it',
      setUp: offline,
      build: build,
      seed: () => listed(all),
      act: (bloc) => bloc.add(const UniversitiesEvent.refreshed()),
      expect: () => [
        listed(all).copyWith(refreshFailure: const Failure.network()),
      ],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'a list that came back empty shows the empty state',
      setUp: () => answer(const Right([]), refresh: true),
      build: build,
      seed: () => listed(all),
      act: (bloc) => bloc.add(const UniversitiesEvent.refreshed()),
      expect: () => [const UniversitiesState(status: CatalogueStatus.empty)],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'from the empty state (U.11): the list, once there is one',
      setUp: () => answer(Right(fresh), refresh: true),
      build: build,
      seed: () => const UniversitiesState(status: CatalogueStatus.empty),
      act: (bloc) => bloc.add(const UniversitiesEvent.refreshed()),
      expect: () => [listed(fresh)],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'from the offline state: reloads in place, without placeholders',
      setUp: () => answer(Right(all), refresh: true),
      build: build,
      seed: () => offlineState,
      act: (bloc) => bloc.add(const UniversitiesEvent.refreshed()),
      expect: () => [listed(all)],
    );

    test('completes its completer when the reload ends', () async {
      final pending = Completer<Either<Failure, List<University>>>();
      when(() => getUniversities(any())).thenAnswer((_) => pending.future);
      final bloc = build();
      final done = Completer<void>();
      bloc.add(UniversitiesEvent.refreshed(done: done));
      await pumpEventQueue();
      expect(done.isCompleted, isFalse);
      pending.complete(Right(all));
      await expectLater(done.future, completes);
      await bloc.close();
    });

    test('a pull while loading completes at once and asks nothing', () async {
      final pending = Completer<Either<Failure, List<University>>>();
      when(() => getUniversities(any())).thenAnswer((_) => pending.future);
      final bloc = build()..add(const UniversitiesEvent.started());
      await pumpEventQueue();
      final done = Completer<void>();
      bloc.add(UniversitiesEvent.refreshed(done: done));
      await expectLater(done.future, completes);
      pending.complete(Right(all));
      await pumpEventQueue();
      verify(() => getUniversities(any())).called(1);
      await bloc.close();
    });
  });

  group('search (US2, R11)', () {
    final apu = CatalogueSamples.university();
    final ucsi = CatalogueSamples.university(id: 2, name: 'UCSI');
    final arabic = CatalogueSamples.university(id: 3, name: 'جامعة تايلورز');
    final three = [apu, ucsi, arabic];
    const wait = Duration(milliseconds: 300);

    UniversitiesState searched(String query, List<University> matches) =>
        listed(three).copyWith(
          query: query,
          matches: matches,
          others: [
            for (final u in three)
              if (!matches.contains(u)) u,
          ],
        );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'matches first, the rest as others, in catalogue order',
      build: build,
      seed: () => listed(three),
      act: (bloc) => bloc.add(const UniversitiesEvent.queryChanged('ucsi')),
      wait: wait,
      expect: () => [
        searched('ucsi', [ucsi]),
      ],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'three fast keystrokes give one result, from the last text',
      build: build,
      seed: () => listed(three),
      act: (bloc) => bloc
        ..add(const UniversitiesEvent.queryChanged('a'))
        ..add(const UniversitiesEvent.queryChanged('ap'))
        ..add(const UniversitiesEvent.queryChanged('apu')),
      wait: wait,
      expect: () => [
        searched('apu', [apu]),
      ],
    );

    test('nothing applies before the debounce has passed', () async {
      final bloc = build()
        ..emit(listed(three))
        ..add(const UniversitiesEvent.queryChanged('ucsi'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(bloc.state.query, isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(bloc.state.query, 'ucsi');
      await bloc.close();
    });

    test('the latest text wins over an earlier burst', () async {
      final bloc = build()
        ..emit(listed(three))
        ..add(const UniversitiesEvent.queryChanged('ucsi'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      bloc.add(const UniversitiesEvent.queryChanged('apu'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(bloc.state.matches, [apu]);
      await bloc.close();
    });

    blocTest<UniversitiesBloc, UniversitiesState>(
      'an Arabic name matches, folded (alef, taa marbuta)',
      build: build,
      seed: () => listed(three),
      act: (bloc) => bloc.add(const UniversitiesEvent.queryChanged('جامعه')),
      wait: wait,
      // "جامعة APU" and "جامعة تايلورز" both hold the folded word.
      expect: () => [
        searched('جامعه', [apu, arabic]),
      ],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'no match: no matches, everyone in others, status unchanged',
      build: build,
      seed: () => listed(three),
      act: (bloc) => bloc.add(const UniversitiesEvent.queryChanged('oxford')),
      wait: wait,
      expect: () => [searched('oxford', const [])],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'Cleared brings every university back at once',
      build: build,
      seed: () => searched('oxford', const []),
      act: (bloc) => bloc.add(const UniversitiesEvent.cleared()),
      expect: () => [listed(three)],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'a text still waiting when Cleared comes is dropped',
      build: build,
      seed: () => listed(three),
      act: (bloc) => bloc
        ..add(const UniversitiesEvent.queryChanged('oxford'))
        ..add(const UniversitiesEvent.cleared()),
      wait: wait,
      // Cleared re-emits the same unfiltered state, so nothing new shows.
      expect: () => <UniversitiesState>[],
      verify: (bloc) => expect(bloc.state.query, isEmpty),
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'a refresh keeps the query and applies it to the new list',
      setUp: () => answer(
        Right([CatalogueSamples.university(id: 7, name: 'APU City'), ucsi]),
        refresh: true,
      ),
      build: build,
      seed: () => searched('apu', [apu]),
      act: (bloc) => bloc.add(const UniversitiesEvent.refreshed()),
      expect: () => [
        UniversitiesState(
          status: CatalogueStatus.success,
          all: [
            CatalogueSamples.university(id: 7, name: 'APU City'),
            ucsi,
          ],
          query: 'apu',
          matches: [CatalogueSamples.university(id: 7, name: 'APU City')],
          others: [ucsi],
        ),
      ],
    );

    blocTest<UniversitiesBloc, UniversitiesState>(
      'a text typed while loading filters the list when it arrives',
      setUp: () => answer(Right(three)),
      build: build,
      act: (bloc) async {
        bloc.add(const UniversitiesEvent.queryChanged('ucsi'));
        await Future<void>.delayed(wait);
        bloc.add(const UniversitiesEvent.started());
      },
      wait: wait,
      expect: () => [
        const UniversitiesState(query: 'ucsi'),
        searched('ucsi', [ucsi]),
      ],
    );

    test('event toString never shows the text (FR-040)', () {
      const event = UniversitiesEvent.queryChanged('secret text');
      expect(event.toString(), isNot(contains('secret text')));
      expect(event.toString(), contains('hidden'));
      expect(
        const UniversitiesEvent.queryChanged('').toString(),
        contains('empty'),
      );
    });
  });

  test('toString never shows the query (FR-040)', () {
    const state = UniversitiesState(query: 'secret text');
    expect(state.toString(), isNot(contains('secret text')));
    expect(state.toString(), contains('query: hidden'));
    expect(const UniversitiesState().toString(), contains('query: none'));
  });
}
