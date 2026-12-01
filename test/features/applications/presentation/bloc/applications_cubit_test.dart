import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_applications_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../applications_mocks.dart';

const _secret = 'Secret Programme';

ApplicationSummary _application(
  int id, {
  int departmentId = 1,
  int? programmeId = 29,
}) => ApplicationSummary(
  id: id,
  departmentId: departmentId,
  sentOn: DateTime(2026, 11, 25),
  programmeName: programmeId == null ? null : _secret,
  firstProgrammeId: programmeId,
  universities: [
    if (programmeId != null)
      AppliedUniversity(
        universityId: 1,
        programmeId: programmeId,
        programmeName: _secret,
        universityName: 'Secret University',
      ),
  ],
);

const _diploma = Level(id: 6, nameEn: 'Diploma', nameAr: 'دبلومه');
const _accounting = ApplicationLabels(
  fieldName: 'Accounting, banking, finance',
  level: _diploma,
);

Either<Failure, List<ApplicationSummary>> _ok(List<ApplicationSummary> items) =>
    Right(items);

void main() {
  late MockGetApplicationsUseCase getApplications;
  late MockWatchApplicationsChangesUseCase watchChanges;
  late MockGetApplicationLabelsUseCase getLabels;
  late MockGetConnectivityStatusUseCase getConnectivity;
  late StreamController<void> changes;
  late ApplicationsCubit cubit;

  void answerList(Either<Failure, List<ApplicationSummary>> result) =>
      when(() => getApplications(any())).thenAnswer((_) async => result);

  void answerLabels(ApplicationLabels labels) => when(
    () => getLabels(any()),
  ).thenAnswer((_) async => Right(labels));

  void online({bool value = true}) =>
      when(() => getConnectivity(any())).thenAnswer(
        (_) async => Right(
          value ? ConnectivityStatus.online : ConnectivityStatus.offline,
        ),
      );

  ApplicationsCubit build() => ApplicationsCubit(
    getApplications: getApplications,
    watchChanges: watchChanges,
    getLabels: getLabels,
    getConnectivity: getConnectivity,
  );

  // The states the cubit emits from now on.
  List<ApplicationsState> record() {
    final states = <ApplicationsState>[];
    cubit.stream.listen(states.add);
    return states;
  }

  ApplicationsLoaded loaded(
    ApplicationsState state,
  ) => state is ApplicationsLoaded ? state : fail('expected loaded: $state');

  setUpAll(() {
    registerFallbackValue(const GetApplicationsParams());
    registerFallbackValue(const GetApplicationLabelsParams(departmentId: 1));
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    getApplications = MockGetApplicationsUseCase();
    watchChanges = MockWatchApplicationsChangesUseCase();
    getLabels = MockGetApplicationLabelsUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    changes = StreamController<void>.broadcast();
    when(() => watchChanges(any())).thenAnswer((_) => changes.stream);
    online();
    answerLabels(ApplicationLabels.none);
    cubit = build();
  });

  tearDown(() async {
    await cubit.close();
    await changes.close();
  });

  group('load', () {
    test('starts in loading', () {
      expect(cubit.state, const ApplicationsState.loading());
    });

    test("loading → loaded, then each card's labels merge in", () async {
      answerList(_ok([_application(2), _application(1)]));
      answerLabels(_accounting);
      final states = record();

      await cubit.load();
      await pumpEventQueue();

      // The first `loading` goes out even though it equals the initial
      // state: a cubit always emits its first state.
      expect(states.first, const ApplicationsState.loading());
      final shown = states.whereType<ApplicationsLoaded>().toList();
      expect(shown, hasLength(2));
      expect(shown[0].items.map((a) => a.id), [2, 1]);
      expect(shown[0].labels, isEmpty);
      expect(shown[0].refreshing, isFalse);
      expect(shown[1].labels, {1: _accounting, 2: _accounting});
    });

    test('an empty list → empty', () async {
      answerList(_ok(const []));
      final states = record();

      await cubit.load();
      await pumpEventQueue();

      expect(states, [
        const ApplicationsState.loading(),
        const ApplicationsState.empty(),
      ]);
      verifyNever(() => getLabels(any()));
    });

    test('a server error → failure', () async {
      answerList(const Left(Failure.server(statusCode: 500)));
      final states = record();

      await cubit.load();
      await pumpEventQueue();

      expect(states, [
        const ApplicationsState.loading(),
        const ApplicationsState.failure(Failure.server(statusCode: 500)),
      ]);
    });

    test('a timeout is an error with Try again, not offline', () async {
      answerList(const Left(Failure.timeout()));
      final states = record();

      await cubit.load();
      await pumpEventQueue();

      expect(states, [
        const ApplicationsState.loading(),
        const ApplicationsState.failure(Failure.timeout()),
      ]);
    });

    test('a NetworkFailure → offline', () async {
      answerList(const Left(Failure.network()));
      final states = record();

      await cubit.load();
      await pumpEventQueue();

      expect(states, [
        const ApplicationsState.loading(),
        const ApplicationsState.offline(),
      ]);
    });

    test(
      'offline by the connectivity check → offline, with no request',
      () async {
        online(value: false);
        answerList(_ok([_application(1)]));
        final states = record();

        await cubit.load();
        await pumpEventQueue();

        expect(states, [
          const ApplicationsState.loading(),
          const ApplicationsState.offline(),
        ]);
        verifyNever(() => getApplications(any()));
      },
    );

    test('a connectivity check that fails is read as online', () async {
      when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
      answerList(_ok([_application(1)]));

      await cubit.load();

      verify(() => getApplications(any())).called(1);
      expect(cubit.state, isA<ApplicationsLoaded>());
    });

    test('a 401 shows no error state: the session flow signs out', () async {
      answerList(const Left(Failure.unauthorized()));
      final states = record();

      await cubit.load();
      await pumpEventQueue();

      // Only the loading state: no failure, no offline.
      expect(states, [const ApplicationsState.loading()]);
      expect(cubit.state, const ApplicationsState.loading());
    });

    test(
      'asks without refresh: the repository decides what is fresh',
      () async {
        answerList(_ok([_application(1)]));
        await cubit.load();
        verify(
          () => getApplications(const GetApplicationsParams()),
        ).called(1);
      },
    );

    test('always passes through loading, so a list from before is never '
        'shown again', () async {
      answerList(_ok([_application(1)]));
      await cubit.load();
      expect(cubit.state, isA<ApplicationsLoaded>());

      final reply = Completer<Either<Failure, List<ApplicationSummary>>>();
      when(() => getApplications(any())).thenAnswer((_) => reply.future);
      final states = record();
      unawaited(cubit.load());
      await pumpEventQueue();

      expect(states, [const ApplicationsState.loading()]);
      reply.complete(_ok([_application(9)]));
      await pumpEventQueue();
      expect(loaded(cubit.state).items.single.id, 9);
      expect(
        loaded(cubit.state).labels.containsKey(1),
        isFalse,
        reason: 'nothing kept',
      );
    });

    test('Try again after a failure loads again', () async {
      answerList(const Left(Failure.server(statusCode: 500)));
      await cubit.load();
      answerList(_ok([_application(1)]));
      await cubit.load();
      expect(cubit.state, isA<ApplicationsLoaded>());
    });
  });

  group('refresh', () {
    Future<void> showTwo() async {
      answerList(_ok([_application(2), _application(1)]));
      answerLabels(_accounting);
      await cubit.load();
      await pumpEventQueue();
    }

    test('keeps the cards with refreshing true until the answer', () async {
      await showTwo();
      final reply = Completer<Either<Failure, List<ApplicationSummary>>>();
      when(() => getApplications(any())).thenAnswer((_) => reply.future);
      final states = record();

      final done = cubit.refresh();
      await pumpEventQueue();

      expect(states, hasLength(1));
      expect(loaded(states.single).refreshing, isTrue);
      expect(loaded(states.single).items.map((a) => a.id), [2, 1]);
      verify(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).called(1);

      reply.complete(_ok([_application(3), _application(2), _application(1)]));
      await done;

      final last = loaded(cubit.state);
      expect(last.refreshing, isFalse);
      expect(last.items.map((a) => a.id), [3, 2, 1]);
    });

    test(
      'the labels already known stay, with no new lookup for them',
      () async {
        await showTwo();
        clearInteractions(getLabels);
        answerList(_ok([_application(3), _application(2), _application(1)]));
        final states = record();

        await cubit.refresh();
        await pumpEventQueue();

        // The first state of the pull still shows the labels.
        expect(loaded(states.first).labels, {1: _accounting, 2: _accounting});
        // Application 3 is new: one lookup, for it alone.
        verify(() => getLabels(any())).called(1);
        expect(loaded(cubit.state).labels.keys.toSet(), {1, 2, 3});
      },
    );

    test(
      'a lookup that found nothing is tried again on the next pull',
      () async {
        answerList(_ok([_application(1)]));
        await cubit.load(); // the labels come back empty
        await pumpEventQueue();
        clearInteractions(getLabels);
        answerLabels(_accounting);

        await cubit.refresh();
        await pumpEventQueue();

        verify(() => getLabels(any())).called(1);
        expect(loaded(cubit.state).labels, {1: _accounting});
      },
    );

    test('the future ends without waiting for the labels', () async {
      await showTwo();
      final pending = Completer<Either<Failure, ApplicationLabels>>();
      when(() => getLabels(any())).thenAnswer((_) => pending.future);
      answerList(_ok([_application(5, programmeId: 50)]));

      await cubit.refresh().timeout(const Duration(seconds: 1));

      expect(loaded(cubit.state).refreshing, isFalse);
      pending.complete(const Right(_accounting));
    });

    test('a failed pull keeps the cards and signals once', () async {
      await showTwo();
      answerList(const Left(Failure.server(statusCode: 500)));
      final states = record();

      await cubit.refresh();
      await pumpEventQueue();

      expect(states, hasLength(2));
      final failed = loaded(states.last);
      expect(failed.refreshing, isFalse);
      expect(failed.items.map((a) => a.id), [2, 1]);
      expect(
        failed.effect,
        isA<ApplicationsRefreshFailedEffect>().having(
          (e) => e.failure,
          'failure',
          const Failure.server(statusCode: 500),
        ),
      );
    });

    test(
      'two failed pulls in a row signal twice (each effect is new)',
      () async {
        await showTwo();
        answerList(const Left(Failure.network()));
        final states = record();

        await cubit.refresh();
        await cubit.refresh();
        await pumpEventQueue();

        final effects = [
          for (final state in states)
            if (state is ApplicationsLoaded && state.effect != null)
              state.effect,
        ];
        expect(effects, hasLength(2));
        expect(effects[0], isNot(same(effects[1])));
      },
    );

    test('a pull while offline keeps the cards, signals, and sends no '
        'request', () async {
      await showTwo();
      clearInteractions(getApplications);
      online(value: false);
      final states = record();

      await cubit.refresh();
      await pumpEventQueue();

      verifyNever(() => getApplications(any()));
      final last = loaded(states.last);
      expect(last.refreshing, isFalse);
      expect(last.items, hasLength(2));
      expect(
        (last.effect! as ApplicationsRefreshFailedEffect).failure,
        const Failure.network(),
      );
    });

    test('a 401 over the cards stops refreshing and signals nothing', () async {
      await showTwo();
      answerList(const Left(Failure.unauthorized()));
      final states = record();

      await cubit.refresh();
      await pumpEventQueue();

      final last = loaded(states.last);
      expect(last.refreshing, isFalse);
      expect(last.effect, isNull);
      expect(last.items, hasLength(2));
    });

    test('a pull that finds none shows empty', () async {
      await showTwo();
      answerList(_ok(const []));

      await cubit.refresh();

      expect(cubit.state, const ApplicationsState.empty());
    });

    test('with no cards showing it does what load does', () async {
      answerList(const Left(Failure.server(statusCode: 500)));
      await cubit.load();
      answerList(_ok([_application(1)]));

      await cubit.refresh();

      expect(cubit.state, isA<ApplicationsLoaded>());
    });
  });

  group('refresh with no cards showing', () {
    test('from empty: loading, then loaded, asking the server', () async {
      answerList(_ok(const []));
      await cubit.load();
      expect(cubit.state, const ApplicationsState.empty());
      // An application sent elsewhere since the empty list was cached.
      answerList(_ok([_application(1)]));
      final states = record();

      await cubit.refresh();
      await pumpEventQueue();

      expect(states.first, const ApplicationsState.loading());
      expect(loaded(states[1]).items.single.id, 1);
      expect(loaded(states[1]).refreshing, isFalse);
      verify(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).called(1);
    });

    test('from offline: asks the server', () async {
      answerList(const Left(Failure.network()));
      await cubit.load();
      expect(cubit.state, const ApplicationsState.offline());
      answerList(_ok([_application(1)]));

      await cubit.refresh();

      verify(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).called(1);
      expect(cubit.state, isA<ApplicationsLoaded>());
    });

    test('from failure: asks the server', () async {
      answerList(const Left(Failure.server(statusCode: 500)));
      await cubit.load();
      expect(cubit.state, isA<ApplicationsFailure>());
      answerList(_ok([_application(1)]));

      await cubit.refresh();

      verify(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).called(1);
      expect(cubit.state, isA<ApplicationsLoaded>());
    });

    test('load still reads the session copy, without refresh', () async {
      answerList(_ok(const []));
      await cubit.load();
      verify(() => getApplications(const GetApplicationsParams())).called(1);
      verifyNever(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      );
    });
  });

  group('labels', () {
    test('arrive later and merge as each lands, in any order', () async {
      final first = Completer<Either<Failure, ApplicationLabels>>();
      final second = Completer<Either<Failure, ApplicationLabels>>();
      when(() => getLabels(any())).thenAnswer((invocation) {
        final params =
            invocation.positionalArguments.single as GetApplicationLabelsParams;
        return params.programmeId == 29 ? first.future : second.future;
      });
      answerList(
        _ok([_application(2, programmeId: 30), _application(1)]),
      );
      await cubit.load();
      await pumpEventQueue();
      expect(loaded(cubit.state).labels, isEmpty);

      second.complete(const Right(ApplicationLabels(fieldName: 'Second')));
      await pumpEventQueue();
      expect(loaded(cubit.state).labels.keys, [2]);

      first.complete(const Right(_accounting));
      await pumpEventQueue();
      expect(loaded(cubit.state).labels[1], _accounting);
      expect(loaded(cubit.state).labels[2]?.fieldName, 'Second');
    });

    test('two applications with the same department and programme share '
        'one lookup', () async {
      answerList(
        _ok([_application(3), _application(2), _application(1)]),
      );
      answerLabels(_accounting);

      await cubit.load();
      await pumpEventQueue();

      verify(() => getLabels(any())).called(1);
      expect(loaded(cubit.state).labels, {
        1: _accounting,
        2: _accounting,
        3: _accounting,
      });
    });

    test(
      'the same programme in another department is another lookup',
      () async {
        answerList(
          _ok([_application(2, departmentId: 2), _application(1)]),
        );

        await cubit.load();
        await pumpEventQueue();

        verify(() => getLabels(any())).called(2);
      },
    );

    test('an application with no items asks for its field only', () async {
      answerList(_ok([_application(1, programmeId: null)]));

      await cubit.load();
      await pumpEventQueue();

      verify(
        () => getLabels(
          const GetApplicationLabelsParams(departmentId: 1),
        ),
      ).called(1);
    });

    test('run at most ${ApplicationsCubit.labelConcurrency} at a time, in '
        "the list's order", () async {
      final started = <int>[];
      final replies = <int, Completer<Either<Failure, ApplicationLabels>>>{};
      when(() => getLabels(any())).thenAnswer((invocation) {
        final params =
            invocation.positionalArguments.single as GetApplicationLabelsParams;
        final id = params.programmeId!;
        started.add(id);
        return (replies[id] = Completer()).future;
      });
      answerList(
        _ok([
          for (var id = 1; id <= 5; id++) _application(id, programmeId: id),
        ]),
      );

      await cubit.load();
      await pumpEventQueue();

      expect(started, [1, 2, 3]);
      replies[1]!.complete(const Right(_accounting));
      await pumpEventQueue();
      expect(started, [1, 2, 3, 4]);
      for (final id in [2, 3, 4, 5]) {
        replies[id]!.complete(const Right(_accounting));
        await pumpEventQueue();
      }
      expect(started, [1, 2, 3, 4, 5]);
      expect(loaded(cubit.state).labels, hasLength(5));
    });

    test('a lookup that throws leaves the card without labels and raises no '
        'error', () async {
      when(() => getLabels(any())).thenThrow(StateError('boom'));
      answerList(_ok([_application(1)]));

      await cubit.load();
      await pumpEventQueue();

      expect(loaded(cubit.state).labels, isEmpty);
    });

    test('a label that arrives after a newer load is dropped', () async {
      final late = Completer<Either<Failure, ApplicationLabels>>();
      when(() => getLabels(any())).thenAnswer((_) => late.future);
      answerList(_ok([_application(1)]));
      await cubit.load();
      await pumpEventQueue();

      // A newer load, for another list.
      answerList(_ok([_application(7, programmeId: 70)]));
      when(
        () => getLabels(any()),
      ).thenAnswer(
        (_) async => const Right(ApplicationLabels(fieldName: 'New')),
      );
      await cubit.load();
      await pumpEventQueue();

      late.complete(const Right(_accounting));
      await pumpEventQueue();

      expect(loaded(cubit.state).items.single.id, 7);
      expect(loaded(cubit.state).labels, {
        7: const ApplicationLabels(fieldName: 'New'),
      });
    });

    test('lookups still queued when a newer load starts never reach the '
        'catalogue', () async {
      final started = <int>[];
      final replies = <Completer<Either<Failure, ApplicationLabels>>>[];
      when(() => getLabels(any())).thenAnswer((invocation) {
        final params =
            invocation.positionalArguments.single as GetApplicationLabelsParams;
        started.add(params.programmeId!);
        final reply = Completer<Either<Failure, ApplicationLabels>>();
        replies.add(reply);
        return reply.future;
      });
      answerList(
        _ok([
          for (var id = 1; id <= 5; id++) _application(id, programmeId: id),
        ]),
      );
      await cubit.load();
      await pumpEventQueue();
      expect(started, [1, 2, 3]);

      answerList(_ok([_application(9, programmeId: 90)]));
      await cubit.load();
      await pumpEventQueue();
      for (final reply in List.of(replies)) {
        reply.complete(const Right(ApplicationLabels.none));
      }
      await pumpEventQueue();

      // 4 and 5 were queued behind the old list: they were skipped.
      expect(started, isNot(contains(4)));
      expect(started, isNot(contains(5)));
      expect(started, contains(90));
    });
  });

  group('changes', () {
    Future<void> showOne() async {
      answerList(_ok([_application(1)]));
      await cubit.load();
      await pumpEventQueue();
    }

    test('a change reloads over the cards, as a refresh', () async {
      await showOne();
      answerList(_ok([_application(2), _application(1)]));
      final states = record();

      changes.add(null);
      await pumpEventQueue();

      verify(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).called(1);
      expect(loaded(states.first).refreshing, isTrue);
      expect(loaded(states.first).items.map((a) => a.id), [1]);
      expect(loaded(cubit.state).items.map((a) => a.id), [2, 1]);
      expect(loaded(cubit.state).refreshing, isFalse);
    });

    test('a change shows a new application on a list that was empty', () async {
      answerList(_ok(const []));
      await cubit.load();
      answerList(_ok([_application(1)]));

      changes.add(null);
      await pumpEventQueue();

      expect(loaded(cubit.state).items.single.id, 1);
    });

    test('a change before the first load starts nothing', () async {
      answerList(_ok([_application(1)]));

      changes.add(null);
      await pumpEventQueue();

      verifyNever(() => getApplications(any()));
      expect(cubit.state, const ApplicationsState.loading());
    });

    test(
      'close cancels the subscription: a later change starts nothing',
      () async {
        await showOne();
        clearInteractions(getApplications);

        await cubit.close();
        changes.add(null);
        await pumpEventQueue();

        verifyNever(() => getApplications(any()));
        expect(changes.hasListener, isFalse);
      },
    );

    test('nothing but load, refresh and changes starts a request', () async {
      // Nothing in the cubit watches the repository being cleared; a
      // sign-out leaves the cubit exactly as it was.
      await showOne();
      clearInteractions(getApplications);

      await pumpEventQueue();

      verifyNever(() => getApplications(any()));
    });
  });

  group('close', () {
    test('drops answers and labels still on their way', () async {
      final list = Completer<Either<Failure, List<ApplicationSummary>>>();
      when(() => getApplications(any())).thenAnswer((_) => list.future);
      final states = record();
      final loading = cubit.load();
      await pumpEventQueue();

      await cubit.close();
      list.complete(_ok([_application(1)]));
      await loading;
      await pumpEventQueue();

      // Only the loading state went out, before the close.
      expect(states, [const ApplicationsState.loading()]);
      verifyNever(() => getLabels(any()));
    });

    test('a label that lands after close is dropped', () async {
      final label = Completer<Either<Failure, ApplicationLabels>>();
      when(() => getLabels(any())).thenAnswer((_) => label.future);
      answerList(_ok([_application(1)]));
      await cubit.load();
      await pumpEventQueue();
      final states = record();

      await cubit.close();
      label.complete(const Right(_accounting));
      await pumpEventQueue();

      expect(states, isEmpty);
    });
  });

  group('privacy', () {
    test('a loaded state prints no programme or university name', () async {
      answerList(_ok([_application(2), _application(1)]));
      answerLabels(_accounting);
      await cubit.load();
      await pumpEventQueue();

      final text = cubit.state.toString();

      expect(text, contains('ApplicationsState.loaded'));
      expect(text, isNot(contains(_secret)));
      expect(text, isNot(contains('Secret University')));
    });
  });

  blocTest<ApplicationsCubit, ApplicationsState>(
    'bloc_test: load emits the list, then its labels',
    setUp: () {
      answerList(_ok([_application(1)]));
      answerLabels(_accounting);
    },
    build: build,
    act: (cubit) => cubit.load(),
    wait: Duration.zero,
    expect: () => [
      const ApplicationsState.loading(),
      ApplicationsState.loaded(items: [_application(1)]),
      ApplicationsState.loaded(
        items: [_application(1)],
        labels: const {1: _accounting},
      ),
    ],
  );
}
