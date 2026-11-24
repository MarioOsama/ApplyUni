import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/toggle_university_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../apply_mocks.dart';
import '../../apply_samples.dart';

final List<Offering> _offerings = [
  ApplySamples.offering(1, programme: ApplySamples.programme()),
  for (var id = 2; id <= 13; id++) ApplySamples.offering(id),
];

void main() {
  late MockFindOfferingsUseCase find;
  late MockToggleUniversityUseCase toggle;
  late MockWatchSelectionUseCase watch;
  late MockClearSelectionUseCase clear;
  late MockRefreshSelectionUseCase refresh;
  late MockGetConnectivityStatusUseCase connectivity;
  late StreamController<Selection?> selections;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      FindOfferingsParams(
        subject: ApplySamples.programme(),
        startUniversityId: 1,
      ),
    );
    registerFallbackValue(
      ToggleUniversityParams(
        subject: ApplySamples.programme(),
        startUniversityId: 1,
        offering: ApplySamples.offering(1),
      ),
    );
    registerFallbackValue(<Offering>[]);
  });

  setUp(() {
    find = MockFindOfferingsUseCase();
    toggle = MockToggleUniversityUseCase();
    watch = MockWatchSelectionUseCase();
    clear = MockClearSelectionUseCase();
    refresh = MockRefreshSelectionUseCase();
    connectivity = MockGetConnectivityStatusUseCase();
    selections = StreamController<Selection?>.broadcast();
    addTearDown(selections.close);
    when(() => watch.current).thenReturn(ApplySamples.selection([1, 2]));
    when(() => watch(any())).thenAnswer((_) => selections.stream);
    when(() => find.cached(any())).thenReturn(null);
    when(() => find(any())).thenAnswer((_) async => Right(_offerings));
    when(() => connectivity(any())).thenAnswer(
      (_) async => const Right(ConnectivityStatus.online),
    );
    when(() => toggle(any())).thenReturn(ToggleOutcome.added);
  });

  PickUniversitiesCubit build() => PickUniversitiesCubit(
    findOfferings: find,
    toggleUniversity: toggle,
    watchSelection: watch,
    clearSelection: clear,
    refreshSelection: refresh,
    getConnectivity: connectivity,
  );

  group('load', () {
    blocTest<PickUniversitiesCubit, PickUniversitiesState>(
      "online: the selection's programme and ticks, loading, then the rows; "
      "the picks take their rows' records (FR-003a)",
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        PickUniversitiesState(
          subject: ApplySamples.programme(),
          startUniversityId: 1,
          picked: const {1, 2},
        ),
        PickUniversitiesState(
          status: PickUniversitiesStatus.success,
          subject: ApplySamples.programme(),
          startUniversityId: 1,
          picked: const {1, 2},
          offerings: _offerings,
        ),
      ],
      verify: (_) {
        verify(
          () => find(
            FindOfferingsParams(
              subject: ApplySamples.programme(),
              startUniversityId: 1,
            ),
          ),
        ).called(1);
        verify(() => refresh(_offerings)).called(1);
      },
    );

    blocTest<PickUniversitiesCubit, PickUniversitiesState>(
      'found earlier this session: shown at once, offline too, with no '
      'connection check (R15)',
      setUp: () {
        when(() => find.cached(any())).thenReturn(_offerings);
        when(() => connectivity(any())).thenAnswer(
          (_) async => const Right(ConnectivityStatus.offline),
        );
      },
      build: build,
      act: (cubit) => cubit.load(),
      skip: 1,
      expect: () => [
        isA<PickUniversitiesState>()
            .having((s) => s.status, 'status', PickUniversitiesStatus.success)
            .having((s) => s.offerings, 'offerings', _offerings),
      ],
      verify: (_) {
        verifyNever(() => connectivity(any()));
        verifyNever(() => find(any()));
        verify(() => refresh(_offerings)).called(1);
      },
    );

    blocTest<PickUniversitiesCubit, PickUniversitiesState>(
      'offline with nothing found yet: the offline state, no search',
      setUp: () => when(() => connectivity(any())).thenAnswer(
        (_) async => const Right(ConnectivityStatus.offline),
      ),
      build: build,
      act: (cubit) => cubit.load(),
      skip: 1,
      expect: () => [
        isA<PickUniversitiesState>().having(
          (s) => s.status,
          'status',
          PickUniversitiesStatus.offline,
        ),
      ],
      verify: (_) => verifyNever(() => find(any())),
    );

    blocTest<PickUniversitiesCubit, PickUniversitiesState>(
      'a lost connection during the search: offline',
      setUp: () => when(
        () => find(any()),
      ).thenAnswer((_) async => const Left(Failure.network())),
      build: build,
      act: (cubit) => cubit.load(),
      skip: 1,
      expect: () => [
        isA<PickUniversitiesState>().having(
          (s) => s.status,
          'status',
          PickUniversitiesStatus.offline,
        ),
      ],
    );

    blocTest<PickUniversitiesCubit, PickUniversitiesState>(
      'any other failure: the error state; Try again searches again',
      setUp: () {
        var calls = 0;
        when(() => find(any())).thenAnswer(
          (_) async => calls++ == 0
              ? const Left(Failure.server(statusCode: 500))
              : Right(_offerings),
        );
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.retry();
      },
      skip: 1,
      expect: () => [
        isA<PickUniversitiesState>()
            .having((s) => s.status, 'status', PickUniversitiesStatus.failure)
            .having(
              (s) => s.failure,
              'failure',
              const Failure.server(statusCode: 500),
            ),
        isA<PickUniversitiesState>()
            .having((s) => s.status, 'status', PickUniversitiesStatus.loading)
            .having((s) => s.failure, 'failure', isNull),
        isA<PickUniversitiesState>().having(
          (s) => s.status,
          'status',
          PickUniversitiesStatus.success,
        ),
      ],
    );

    blocTest<PickUniversitiesCubit, PickUniversitiesState>(
      'no selection (the route lets none through): the error state',
      setUp: () => when(() => watch.current).thenReturn(null),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<PickUniversitiesState>().having(
          (s) => s.status,
          'status',
          PickUniversitiesStatus.failure,
        ),
      ],
      verify: (_) => verifyNever(() => find(any())),
    );

    blocTest<PickUniversitiesCubit, PickUniversitiesState>(
      'a ticked university past the first 5 shows every row',
      setUp: () =>
          when(() => watch.current).thenReturn(ApplySamples.selection([1, 9])),
      build: build,
      act: (cubit) => cubit.load(),
      skip: 1,
      expect: () => [
        isA<PickUniversitiesState>()
            .having((s) => s.showAll, 'showAll', isTrue)
            .having((s) => s.hiddenCount, 'hiddenCount', 0),
      ],
    );
  });

  group('the ticks mirror the selection', () {
    blocTest<PickUniversitiesCubit, PickUniversitiesState>(
      'each change of the selection; none keeps the programme so a tick '
      'can start again (US1 #6)',
      build: build,
      act: (cubit) async {
        await cubit.load();
        selections.add(ApplySamples.selection([1, 2, 3]));
        await pumpEventQueue();
        selections.add(null);
        await pumpEventQueue();
      },
      skip: 2,
      expect: () => [
        isA<PickUniversitiesState>().having(
          (s) => s.picked,
          'picked',
          {1, 2, 3},
        ),
        isA<PickUniversitiesState>()
            .having((s) => s.picked, 'picked', isEmpty)
            .having((s) => s.subject, 'subject', ApplySamples.programme())
            .having((s) => s.startUniversityId, 'start', 1),
      ],
    );

    blocTest<PickUniversitiesCubit, PickUniversitiesState>(
      'a selection of another programme ticks nothing',
      build: build,
      act: (cubit) async {
        await cubit.load();
        selections.add(
          Selection(
            subject: ApplySamples.programme(name: 'Other'),
            startUniversityId: 1,
            universities: [
              ApplySamples.offering(
                1,
                programme: ApplySamples.programme(name: 'Other'),
              ),
            ],
          ),
        );
        await pumpEventQueue();
      },
      skip: 2,
      expect: () => [
        isA<PickUniversitiesState>().having((s) => s.picked, 'picked', isEmpty),
      ],
    );

    test('5 ticked: limit reached', () {
      expect(
        const PickUniversitiesState(picked: {1, 2, 3, 4, 5}).limitReached,
        isTrue,
      );
      expect(
        const PickUniversitiesState(picked: {1, 2, 3, 4}).limitReached,
        isFalse,
      );
    });
  });

  blocTest<PickUniversitiesCubit, PickUniversitiesState>(
    'toggle passes the programme, the start and the row',
    build: build,
    act: (cubit) async {
      await cubit.load();
      cubit.toggle(_offerings[4]);
    },
    verify: (_) => verify(
      () => toggle(
        ToggleUniversityParams(
          subject: ApplySamples.programme(),
          startUniversityId: 1,
          offering: _offerings[4],
        ),
      ),
    ).called(1),
  );

  blocTest<PickUniversitiesCubit, PickUniversitiesState>(
    'the first 5 rows, then "Show 8 more" adds the rest',
    build: build,
    act: (cubit) async {
      await cubit.load();
      expect(cubit.state.visible, hasLength(5));
      expect(cubit.state.hiddenCount, 8);
      cubit.showMore();
    },
    skip: 2,
    expect: () => [
      isA<PickUniversitiesState>()
          .having((s) => s.visible, 'visible', hasLength(13))
          .having((s) => s.hiddenCount, 'hiddenCount', 0),
    ],
  );

  group('done', () {
    blocTest<PickUniversitiesCubit, PickUniversitiesState>(
      'nothing ticked: the selection is cleared',
      build: build,
      seed: () => const PickUniversitiesState(),
      act: (cubit) => cubit.done(),
      verify: (_) => verify(clear.call).called(1),
    );

    blocTest<PickUniversitiesCubit, PickUniversitiesState>(
      'something ticked: kept',
      build: build,
      seed: () => const PickUniversitiesState(picked: {1}),
      act: (cubit) => cubit.done(),
      verify: (_) => verifyNever(clear.call),
    );
  });

  test('close stops listening to the selection', () async {
    final cubit = build();
    await cubit.load();
    expect(selections.hasListener, isTrue);
    await cubit.close();
    expect(selections.hasListener, isFalse);
  });
}
