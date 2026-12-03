import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoad extends Mock implements LoadNotificationsUseCase {}

class _MockWatch extends Mock implements WatchNotificationsUseCase {}

AppNotification _n(int id, {bool read = false, int minute = 0}) =>
    AppNotification(
      id: id,
      title: 'Secret title $id',
      body: 'Secret body $id',
      sentAt: DateTime(2026, 12, 3, 10, minute),
      isRead: read,
    );

NotificationsSnapshot _snap(
  List<AppNotification> items, {
  int loadedMinute = 0,
}) => NotificationsSnapshot(
  items: items,
  loadedAt: DateTime(2026, 12, 3, 11, loadedMinute),
);

void main() {
  late _MockLoad load;
  late _MockWatch watch;
  late StreamController<NotificationsSnapshot> changes;

  setUpAll(() => registerFallbackValue(const LoadNotificationsParams()));

  setUp(() {
    load = _MockLoad();
    watch = _MockWatch();
    changes = StreamController<NotificationsSnapshot>.broadcast();
    when(() => watch(const NoParams())).thenAnswer((_) => changes.stream);
  });

  tearDown(() => changes.close());

  NotificationsListCubit build() => NotificationsListCubit(
    loadNotifications: load,
    watchNotifications: watch,
  );

  void answer(Either<Failure, NotificationsSnapshot> result) => when(
    () => load(any()),
  ).thenAnswer((_) async => result);

  group('open', () {
    blocTest<NotificationsListCubit, NotificationsListState>(
      'asks the server (forced) and groups unread and read, newest first',
      setUp: () => answer(
        Right(
          _snap([
            _n(1, read: true, minute: 5),
            _n(2, minute: 1),
            _n(3, read: true, minute: 9),
            _n(4, minute: 7),
          ]),
        ),
      ),
      build: build,
      act: (cubit) => cubit.open(),
      verify: (_) => verify(
        () => load(const LoadNotificationsParams(force: true)),
      ).called(1),
      expect: () => [
        isA<NotificationsListState>()
            .having((s) => s.view, 'view', NotificationsListView.content)
            .having((s) => s.newItems.map((n) => n.id), 'new', [4, 2])
            .having((s) => s.earlierItems.map((n) => n.id), 'earlier', [3, 1])
            .having((s) => s.refreshing, 'refreshing', false),
      ],
    );

    blocTest<NotificationsListCubit, NotificationsListState>(
      'shows only the groups that have rows',
      setUp: () => answer(Right(_snap([_n(1), _n(2)]))),
      build: build,
      act: (cubit) => cubit.open(),
      expect: () => [
        isA<NotificationsListState>()
            .having((s) => s.newItems.length, 'new', 2)
            .having((s) => s.earlierItems, 'earlier', isEmpty),
      ],
    );

    blocTest<NotificationsListCubit, NotificationsListState>(
      'shows the empty view for an empty list',
      setUp: () => answer(Right(_snap(const []))),
      build: build,
      act: (cubit) => cubit.open(),
      expect: () => [
        const NotificationsListState(view: NotificationsListView.empty),
      ],
    );

    blocTest<NotificationsListCubit, NotificationsListState>(
      'shows the offline view when there is no connection',
      setUp: () => answer(const Left(Failure.network())),
      build: build,
      act: (cubit) => cubit.open(),
      expect: () => [
        const NotificationsListState(view: NotificationsListView.offline),
      ],
    );

    for (final failure in <Failure>[
      const Failure.timeout(),
      const Failure.server(statusCode: 500),
      const Failure.unknown(),
    ]) {
      blocTest<NotificationsListCubit, NotificationsListState>(
        'shows the error view for ${failure.runtimeType}',
        setUp: () => answer(Left(failure)),
        build: build,
        act: (cubit) => cubit.open(),
        expect: () => [
          NotificationsListState(
            view: NotificationsListView.error,
            failure: failure,
          ),
        ],
      );
    }

    blocTest<NotificationsListCubit, NotificationsListState>(
      'keeps the loading view on 401 (the session handler takes over)',
      setUp: () => answer(const Left(Failure.unauthorized())),
      build: build,
      act: (cubit) => cubit.open(),
      expect: () => <NotificationsListState>[],
    );

    blocTest<NotificationsListCubit, NotificationsListState>(
      'Try again from the error view passes through loading',
      setUp: () {
        var calls = 0;
        when(() => load(any())).thenAnswer(
          (_) async => ++calls == 1
              ? const Left(Failure.timeout())
              : Right(_snap([_n(1)])),
        );
      },
      build: build,
      act: (cubit) async {
        await cubit.open();
        await cubit.open();
      },
      expect: () => [
        isA<NotificationsListState>().having(
          (s) => s.view,
          'view',
          NotificationsListView.error,
        ),
        const NotificationsListState(),
        isA<NotificationsListState>().having(
          (s) => s.view,
          'view',
          NotificationsListView.content,
        ),
      ],
    );

    test('a slower, older answer does not replace a newer one', () async {
      final first = Completer<Either<Failure, NotificationsSnapshot>>();
      var calls = 0;
      when(() => load(any())).thenAnswer(
        (_) =>
            ++calls == 1 ? first.future : Future.value(Right(_snap([_n(2)]))),
      );
      final cubit = build();
      addTearDown(cubit.close);

      final older = cubit.open();
      await cubit.open();
      first.complete(Right(_snap([_n(1)])));
      await older;

      expect(cubit.state.newItems.map((n) => n.id), [2]);
    });

    test('an answer after close is dropped', () async {
      final pending = Completer<Either<Failure, NotificationsSnapshot>>();
      when(() => load(any())).thenAnswer((_) => pending.future);
      final cubit = build();

      final opening = cubit.open();
      await cubit.close();
      pending.complete(Right(_snap([_n(1)])));

      await expectLater(opening, completes);
    });
  });

  group('refresh', () {
    blocTest<NotificationsListCubit, NotificationsListState>(
      'keeps the rows, marks refreshing, then shows the new list',
      setUp: () {
        var calls = 0;
        when(() => load(any())).thenAnswer(
          (_) async => Right(
            ++calls == 1
                ? _snap([_n(1)])
                : _snap([_n(1), _n(2, minute: 3)], loadedMinute: 1),
          ),
        );
      },
      build: build,
      act: (cubit) async {
        await cubit.open();
        await cubit.refresh();
      },
      expect: () => [
        isA<NotificationsListState>().having(
          (s) => s.newItems.length,
          'new',
          1,
        ),
        isA<NotificationsListState>()
            .having((s) => s.refreshing, 'refreshing', true)
            .having((s) => s.newItems.length, 'rows kept', 1),
        isA<NotificationsListState>()
            .having((s) => s.refreshing, 'refreshing', false)
            .having((s) => s.newItems.map((n) => n.id), 'new', [2, 1]),
      ],
      verify: (_) => verify(
        () => load(const LoadNotificationsParams(force: true)),
      ).called(2),
    );

    for (final failure in <Failure>[
      const Failure.network(),
      const Failure.timeout(),
      const Failure.unauthorized(),
    ]) {
      blocTest<NotificationsListCubit, NotificationsListState>(
        'a pull that fails with ${failure.runtimeType} keeps the rows',
        setUp: () {
          var calls = 0;
          when(() => load(any())).thenAnswer(
            (_) async => ++calls == 1 ? Right(_snap([_n(1)])) : Left(failure),
          );
        },
        build: build,
        act: (cubit) async {
          await cubit.open();
          await cubit.refresh();
        },
        expect: () => [
          isA<NotificationsListState>().having(
            (s) => s.view,
            'view',
            NotificationsListView.content,
          ),
          isA<NotificationsListState>().having(
            (s) => s.refreshing,
            'refreshing',
            true,
          ),
          isA<NotificationsListState>()
              .having((s) => s.refreshing, 'refreshing', false)
              .having((s) => s.view, 'view', NotificationsListView.content)
              .having((s) => s.newItems.length, 'rows', 1),
        ],
      );
    }

    blocTest<NotificationsListCubit, NotificationsListState>(
      'a pull that finds the list empty shows the empty view',
      setUp: () {
        var calls = 0;
        when(() => load(any())).thenAnswer(
          (_) async => Right(
            ++calls == 1 ? _snap([_n(1)]) : _snap(const [], loadedMinute: 1),
          ),
        );
      },
      build: build,
      act: (cubit) async {
        await cubit.open();
        await cubit.refresh();
      },
      skip: 2,
      expect: () => [
        const NotificationsListState(view: NotificationsListView.empty),
      ],
    );

    blocTest<NotificationsListCubit, NotificationsListState>(
      'with no rows showing it behaves like open (loading first)',
      setUp: () => answer(const Left(Failure.network())),
      build: build,
      act: (cubit) async {
        await cubit.open();
        answer(Right(_snap([_n(1)])));
        await cubit.refresh();
      },
      expect: () => [
        const NotificationsListState(view: NotificationsListView.offline),
        const NotificationsListState(),
        isA<NotificationsListState>().having(
          (s) => s.view,
          'view',
          NotificationsListView.content,
        ),
      ],
    );
  });

  group('shared store changes', () {
    test('a list loaded elsewhere regroups the rows', () async {
      answer(Right(_snap([_n(1), _n(2, read: true)])));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open();

      changes.add(
        _snap([_n(1), _n(2, read: true), _n(3, minute: 4)], loadedMinute: 5),
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.newItems.map((n) => n.id), [3, 1]);
      expect(cubit.state.earlierItems.map((n) => n.id), [2]);
    });

    test('a read mark does not move a row between groups (FR-011)', () async {
      final first = _snap([_n(1), _n(2)]);
      answer(Right(first));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open();
      final before = cubit.state;

      // The store confirms the read: same list, same `loadedAt`.
      changes
        ..add(first.copyWith(pendingReads: {1}))
        ..add(
          NotificationsSnapshot(
            items: [_n(1, read: true), _n(2)],
            loadedAt: first.loadedAt,
          ),
        );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, before);
      expect(cubit.state.newItems.map((n) => n.id), [2, 1]);
      expect(cubit.state.earlierItems, isEmpty);
    });

    test(
      'a load in flight, a failed load and a cleared store are ignored',
      () async {
        final first = _snap([_n(1)]);
        answer(Right(first));
        final cubit = build();
        addTearDown(cubit.close);
        await cubit.open();
        final before = cubit.state;

        changes
          ..add(first.copyWith(status: NotificationsLoadStatus.loading))
          ..add(
            first.copyWith(
              status: NotificationsLoadStatus.failure,
              failure: const Failure.network(),
              loadedAt: DateTime(2030),
            ),
          )
          ..add(const NotificationsSnapshot());
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state, before);
      },
    );

    test('nothing is shown before open', () async {
      final cubit = build();
      addTearDown(cubit.close);

      changes.add(_snap([_n(1)]));
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, const NotificationsListState());
    });

    test('a list loaded elsewhere replaces the error view', () async {
      answer(const Left(Failure.timeout()));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open();

      changes.add(_snap([_n(1)]));
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.view, NotificationsListView.content);
      expect(cubit.state.failure, isNull);
    });
  });

  test('toString prints no titles or texts (FR-033)', () async {
    answer(Right(_snap([_n(1), _n(2, read: true)])));
    final cubit = build();
    addTearDown(cubit.close);
    await cubit.open();

    final text = cubit.state.toString();

    expect(text, contains('new: 1'));
    expect(text, contains('earlier: 1'));
    expect(text, isNot(contains('Secret')));
  });
}
