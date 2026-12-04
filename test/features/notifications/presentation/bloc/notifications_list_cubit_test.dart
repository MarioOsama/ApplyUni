import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/clear_delivered_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoad extends Mock implements LoadNotificationsUseCase {}

class _MockWatch extends Mock implements WatchNotificationsUseCase {}

class _MockMark extends Mock implements MarkNotificationReadUseCase {}

class _MockClear extends Mock implements ClearDeliveredNotificationsUseCase {}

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
  late _MockMark mark;
  late _MockClear clear;
  late StreamController<NotificationsSnapshot> changes;
  late StreamController<int?> requests;

  setUpAll(() {
    registerFallbackValue(const LoadNotificationsParams());
    registerFallbackValue(const MarkNotificationReadParams(1));
  });

  setUp(() {
    load = _MockLoad();
    watch = _MockWatch();
    mark = _MockMark();
    clear = _MockClear();
    when(
      () => clear(const NoParams()),
    ).thenAnswer((_) async => const Right(unit));
    changes = StreamController<NotificationsSnapshot>.broadcast();
    requests = StreamController<int?>.broadcast();
    when(() => watch(const NoParams())).thenAnswer((_) => changes.stream);
  });

  tearDown(() async {
    await changes.close();
    await requests.close();
  });

  NotificationsListCubit build() => NotificationsListCubit(
    loadNotifications: load,
    watchNotifications: watch,
    markNotificationRead: mark,
    clearDeliveredNotifications: clear,
    highlightRequests: requests.stream,
  );

  void answer(Either<Failure, NotificationsSnapshot> result) => when(
    () => load(any()),
  ).thenAnswer((_) async => result);

  void markAnswers(Either<Failure, Unit> result) =>
      when(() => mark(any())).thenAnswer((_) async => result);

  group('open', () {
    test('clears the notification area once per open (FR-007a), also when '
        'the list fails to load', () async {
      answer(const Left(Failure.timeout()));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open();
      verify(() => clear(const NoParams())).called(1);

      // Try again is `open` too.
      answer(Right(_snap([_n(1)])));
      await cubit.open();
      verify(() => clear(const NoParams())).called(1);
    });

    test('the pull and a list loaded elsewhere do not clear it', () async {
      answer(Right(_snap([_n(1)])));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open();
      clearInteractions(clear);

      await cubit.refresh();
      changes.add(_snap([_n(1), _n(2, minute: 4)], loadedMinute: 5));
      await Future<void>.delayed(Duration.zero);

      verifyNever(() => clear(const NoParams()));
    });

    test(
      'never blocks the load: a clear that hangs does not delay it',
      () async {
        when(() => clear(const NoParams())).thenAnswer(
          (_) => Completer<Either<Failure, Unit>>().future,
        );
        answer(Right(_snap([_n(1)])));
        final cubit = build();
        addTearDown(cubit.close);

        await cubit.open();

        expect(cubit.state.view, NotificationsListView.content);
      },
    );

    test('never fails the load: a clear that throws is swallowed', () async {
      when(() => clear(const NoParams())).thenThrow(StateError('plugin'));
      answer(Right(_snap([_n(1)])));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open();

      expect(cubit.state.view, NotificationsListView.content);
    });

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

  group('tapRow (US2)', () {
    Future<NotificationsListCubit> opened({
      List<AppNotification>? items,
    }) async {
      answer(
        Right(_snap(items ?? [_n(1, minute: 5), _n(2), _n(3, read: true)])),
      );
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open();
      return cubit;
    }

    test('an unread row turns read at once, and stays in New', () async {
      final sent = Completer<Either<Failure, Unit>>();
      when(() => mark(any())).thenAnswer((_) => sent.future);
      final cubit = await opened();

      final tapping = cubit.tapRow(1);

      // Before the server answers.
      expect(cubit.state.readDuringVisit, {1});
      expect(cubit.state.newItems.map((n) => n.id), [1, 2]);
      expect(cubit.state.earlierItems.map((n) => n.id), [3]);
      sent.complete(const Right(unit));
      await tapping;
      expect(cubit.state.readDuringVisit, {1});
      expect(cubit.state.message, const NotificationsMessage.none());
      verify(() => mark(const MarkNotificationReadParams(1))).called(1);
    });

    test('a read row sends nothing (FR-010)', () async {
      final cubit = await opened();

      await cubit.tapRow(3);

      verifyNever(() => mark(any()));
      expect(cubit.state.readDuringVisit, isEmpty);
    });

    test(
      'an unknown id, or a row already read this visit, sends nothing',
      () async {
        markAnswers(const Right(unit));
        final cubit = await opened();

        await cubit.tapRow(99);
        await cubit.tapRow(1);
        await cubit.tapRow(1);

        verify(() => mark(any())).called(1);
      },
    );

    test(
      'a second tap while the first is in flight does nothing (R3)',
      () async {
        final sent = Completer<Either<Failure, Unit>>();
        when(() => mark(any())).thenAnswer((_) => sent.future);
        final cubit = await opened();

        final first = cubit.tapRow(1);
        await cubit.tapRow(1);
        sent.complete(const Right(unit));
        await first;

        verify(() => mark(any())).called(1);
      },
    );

    test('taps on different rows run side by side', () async {
      markAnswers(const Right(unit));
      final cubit = await opened();

      await Future.wait([cubit.tapRow(1), cubit.tapRow(2)]);

      verify(() => mark(any())).called(2);
      expect(cubit.state.readDuringVisit, {1, 2});
    });

    test('nothing is sent before the list shows', () async {
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.tapRow(1);

      verifyNever(() => mark(any()));
    });

    for (final (name, failure) in <(String, Failure)>[
      ('a 400', const Failure.server(statusCode: 400)),
      ('a 500', const Failure.server(statusCode: 500)),
      ('a timeout', const Failure.timeout()),
      ('an unknown failure', const Failure.unknown()),
    ]) {
      test('$name rolls the row back with the refused message', () async {
        markAnswers(Left(failure));
        final cubit = await opened();

        await cubit.tapRow(1);

        expect(cubit.state.readDuringVisit, isEmpty);
        expect(cubit.state.newItems.map((n) => n.id), [1, 2]);
        expect(
          cubit.state.message,
          const NotificationsMessage.markReadFailed(1),
        );
      });
    }

    test('no connection rolls the row back with the offline message', () async {
      markAnswers(const Left(Failure.network()));
      final cubit = await opened();

      await cubit.tapRow(1);

      expect(cubit.state.readDuringVisit, isEmpty);
      expect(
        cubit.state.message,
        const NotificationsMessage.markReadOffline(1),
      );
    });

    test('a 401 rolls the row back and shows no message', () async {
      markAnswers(const Left(Failure.unauthorized()));
      final cubit = await opened();

      await cubit.tapRow(1);

      expect(cubit.state.readDuringVisit, isEmpty);
      expect(cubit.state.message, const NotificationsMessage.none());
    });

    test('retry sends the same row again and clears the message', () async {
      var calls = 0;
      when(() => mark(any())).thenAnswer(
        (_) async =>
            ++calls == 1 ? const Left(Failure.network()) : const Right(unit),
      );
      final cubit = await opened();
      await cubit.tapRow(1);
      cubit.messageShown();

      await cubit.retry(1);

      verify(() => mark(const MarkNotificationReadParams(1))).called(2);
      expect(cubit.state.readDuringVisit, {1});
      expect(cubit.state.message, const NotificationsMessage.none());
    });

    test('a tap clears a message still waiting', () async {
      var calls = 0;
      when(() => mark(any())).thenAnswer(
        (_) async =>
            ++calls == 1 ? const Left(Failure.network()) : const Right(unit),
      );
      final cubit = await opened();
      await cubit.tapRow(1);
      expect(cubit.state.message, isNot(const NotificationsMessage.none()));

      await cubit.tapRow(2);

      expect(cubit.state.message, const NotificationsMessage.none());
    });

    blocTest<NotificationsListCubit, NotificationsListState>(
      'messageShown clears the message once; a second call emits nothing',
      setUp: () => markAnswers(const Left(Failure.network())),
      build: build,
      seed: () => NotificationsListState(
        view: NotificationsListView.content,
        newItems: [_n(1)],
        message: const NotificationsMessage.markReadOffline(1),
      ),
      act: (cubit) {
        cubit
          ..messageShown()
          ..messageShown();
      },
      expect: () => [
        isA<NotificationsListState>().having(
          (s) => s.message,
          'message',
          const NotificationsMessage.none(),
        ),
      ],
    );

    test(
      'Retry after the page closed the cubit sends nothing and does not throw',
      () async {
        markAnswers(const Left(Failure.network()));
        final cubit = await opened();
        await cubit.tapRow(1);
        await cubit.close();

        await expectLater(cubit.retry(1), completes);
        cubit.messageShown();

        verify(() => mark(any())).called(1);
      },
    );

    test('a mark that answers after close changes nothing', () async {
      final sent = Completer<Either<Failure, Unit>>();
      when(() => mark(any())).thenAnswer((_) => sent.future);
      final cubit = await opened();

      final tapping = cubit.tapRow(1);
      await cubit.close();
      sent.complete(const Left(Failure.network()));

      await expectLater(tapping, completes);
    });

    test(
      'a mark that fails after a pull emptied the list shows no message',
      () async {
        final sent = Completer<Either<Failure, Unit>>();
        when(() => mark(any())).thenAnswer((_) => sent.future);
        final cubit = await opened();
        final tapping = cubit.tapRow(1);
        answer(Right(_snap(const [], loadedMinute: 3)));
        await cubit.refresh();

        sent.complete(const Left(Failure.network()));
        await tapping;

        expect(cubit.state.view, NotificationsListView.empty);
        expect(cubit.state.message, const NotificationsMessage.none());
      },
    );

    test('toString prints no titles or texts, only counts', () async {
      markAnswers(const Left(Failure.network()));
      final cubit = await opened();
      await cubit.tapRow(1);

      final text = cubit.state.toString();

      expect(text, contains('read: 0'));
      expect(text, contains('message: NotificationsMarkReadOffline'));
      expect(text, isNot(contains('Secret')));
    });
  });

  group('rows read during the visit (FR-011)', () {
    test('a pull regroups everything: a read row moves to Earlier', () async {
      markAnswers(const Right(unit));
      var calls = 0;
      when(() => load(any())).thenAnswer(
        (_) async => Right(
          ++calls == 1
              ? _snap([_n(1, minute: 5), _n(2)])
              : _snap([_n(1, read: true, minute: 5), _n(2)], loadedMinute: 2),
        ),
      );
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open();
      await cubit.tapRow(1);

      await cubit.refresh();

      expect(cubit.state.newItems.map((n) => n.id), [2]);
      expect(cubit.state.earlierItems.map((n) => n.id), [1]);
      expect(cubit.state.readDuringVisit, isEmpty);
    });

    test('a list loaded elsewhere regroups the others but keeps the row read '
        'in this visit in New, in time order', () async {
      markAnswers(const Right(unit));
      answer(
        Right(_snap([_n(1, minute: 5), _n(2, minute: 1), _n(3, read: true)])),
      );
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open();
      await cubit.tapRow(1);

      // A push refresh: the server now says 1 is read, 2 is read too (from
      // another phone), and 4 is new.
      changes.add(
        _snap([
          _n(1, read: true, minute: 5),
          _n(2, read: true, minute: 1),
          _n(3, read: true),
          _n(4, minute: 8),
        ], loadedMinute: 7),
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.newItems.map((n) => n.id), [4, 1]);
      expect(cubit.state.earlierItems.map((n) => n.id), [2, 3]);
      expect(cubit.state.readDuringVisit, {1});
    });

    test('a read row the new list no longer holds is dropped', () async {
      markAnswers(const Right(unit));
      answer(Right(_snap([_n(1), _n(2)])));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open();
      await cubit.tapRow(1);

      changes.add(_snap([_n(2)], loadedMinute: 7));
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.newItems.map((n) => n.id), [2]);
      expect(cubit.state.readDuringVisit, isEmpty);
    });

    test('a row read after the list showed keeps its read look while a list '
        'loaded elsewhere still says unread', () async {
      final sent = Completer<Either<Failure, Unit>>();
      when(() => mark(any())).thenAnswer((_) => sent.future);
      answer(Right(_snap([_n(1)])));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open();
      final tapping = cubit.tapRow(1);

      changes.add(_snap([_n(1)], loadedMinute: 7));
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.newItems.map((n) => n.id), [1]);
      expect(cubit.state.readDuringVisit, {1});
      sent.complete(const Right(unit));
      await tapping;
    });

    test('a request in flight keeps the read look through a pull', () async {
      final sent = Completer<Either<Failure, Unit>>();
      when(() => mark(any())).thenAnswer((_) => sent.future);
      answer(Right(_snap([_n(1)])));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open();
      final tapping = cubit.tapRow(1);

      answer(Right(_snap([_n(1)], loadedMinute: 3)));
      await cubit.refresh();

      expect(cubit.state.readDuringVisit, {1});
      sent.complete(const Right(unit));
      await tapping;
    });

    test(
      'a refused mark keeps the message through a list loaded elsewhere',
      () async {
        markAnswers(const Left(Failure.network()));
        answer(Right(_snap([_n(1)])));
        final cubit = build();
        addTearDown(cubit.close);
        await cubit.open();
        await cubit.tapRow(1);

        changes.add(_snap([_n(1)], loadedMinute: 7));
        await Future<void>.delayed(Duration.zero);

        expect(
          cubit.state.message,
          const NotificationsMessage.markReadOffline(1),
        );
      },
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

  group('highlight (US6, FR-025, FR-026a)', () {
    // The id 2 is unread, 3 is read, 9 is not in the list.
    final first = _snap([_n(1, minute: 5), _n(2), _n(3, read: true)]);

    test('a row in the loaded list is outlined and marked read, with one '
        'load and one mark', () async {
      answer(Right(first));
      markAnswers(const Right(unit));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open(highlight: 2);

      expect(cubit.state.highlightId, 2);
      expect(cubit.state.readDuringVisit, {2});
      // It keeps its place in New, with the read look, as any row read in
      // a visit (FR-011).
      expect(cubit.state.newItems.map((n) => n.id), [1, 2]);
      verify(() => load(const LoadNotificationsParams(force: true))).called(1);
      verify(() => mark(const MarkNotificationReadParams(2))).called(1);
    });

    test('a row that is already read is outlined and sends nothing', () async {
      answer(Right(first));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open(highlight: 3);

      expect(cubit.state.highlightId, 3);
      expect(cubit.state.readDuringVisit, isEmpty);
      verifyNever(() => mark(any()));
    });

    test('a row missing from the first load is looked for after one forced '
        'reload, then outlined and marked', () async {
      final answers = [
        Right<Failure, NotificationsSnapshot>(
          _snap([_n(1, minute: 5)], loadedMinute: 1),
        ),
        Right<Failure, NotificationsSnapshot>(
          _snap([_n(1, minute: 5), _n(9, minute: 8)], loadedMinute: 2),
        ),
      ];
      when(() => load(any())).thenAnswer((_) async => answers.removeAt(0));
      markAnswers(const Right(unit));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open(highlight: 9);

      expect(cubit.state.highlightId, 9);
      expect(cubit.state.readDuringVisit, {9});
      expect(cubit.state.newItems.map((n) => n.id), [9, 1]);
      verify(() => load(const LoadNotificationsParams(force: true))).called(2);
      verify(() => mark(const MarkNotificationReadParams(9))).called(1);
    });

    test('a row that is never found changes nothing and sends no request '
        '(FR-026a)', () async {
      answer(Right(first));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open(highlight: 9);

      expect(cubit.state.highlightId, isNull);
      expect(cubit.state.readDuringVisit, isEmpty);
      expect(cubit.state.view, NotificationsListView.content);
      // The first load and exactly one reload.
      verify(() => load(const LoadNotificationsParams(force: true))).called(2);
      verifyNever(() => mark(any()));
    });

    test('an empty list is looked at twice too, and shows N.4', () async {
      answer(Right(_snap(const [])));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open(highlight: 9);

      expect(cubit.state.view, NotificationsListView.empty);
      expect(cubit.state.highlightId, isNull);
      verify(() => load(any())).called(2);
      verifyNever(() => mark(any()));
    });

    test(
      'a reload that fails keeps the first list and outlines nothing',
      () async {
        final answers = [
          Right<Failure, NotificationsSnapshot>(first),
          const Left<Failure, NotificationsSnapshot>(Failure.network()),
        ];
        when(() => load(any())).thenAnswer((_) async => answers.removeAt(0));
        final cubit = build();
        addTearDown(cubit.close);

        await cubit.open(highlight: 9);

        expect(cubit.state.view, NotificationsListView.content);
        expect(cubit.state.newItems.map((n) => n.id), [1, 2]);
        expect(cubit.state.highlightId, isNull);
        verifyNever(() => mark(any()));
      },
    );

    test('no highlight asked: no reload and no mark', () async {
      answer(Right(first));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open();

      expect(cubit.state.highlightId, isNull);
      verify(() => load(any())).called(1);
      verifyNever(() => mark(any()));
    });

    test('a failed first load does not reload; Try again outlines the row '
        'the push named', () async {
      answer(const Left(Failure.timeout()));
      markAnswers(const Right(unit));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open(highlight: 2);
      expect(cubit.state.view, NotificationsListView.error);
      verify(() => load(any())).called(1);

      answer(Right(first));
      await cubit.tryAgain();

      expect(cubit.state.highlightId, 2);
      expect(cubit.state.readDuringVisit, {2});
    });

    test('a failed mark keeps the outline and shows N.13', () async {
      answer(Right(first));
      markAnswers(const Left(Failure.network()));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open(highlight: 2);

      expect(cubit.state.highlightId, 2);
      expect(cubit.state.readDuringVisit, isEmpty);
      expect(
        cubit.state.message,
        const NotificationsMessage.markReadOffline(2),
      );
    });

    test('the outline stays through a pull while its row is there and goes '
        'when the row is gone', () async {
      answer(Right(first));
      markAnswers(const Right(unit));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open(highlight: 2);

      answer(
        Right(_snap([_n(1, minute: 5), _n(2, read: true)], loadedMinute: 3)),
      );
      await cubit.refresh();
      expect(cubit.state.highlightId, 2);

      answer(Right(_snap([_n(1, minute: 5)], loadedMinute: 4)));
      await cubit.refresh();
      expect(cubit.state.highlightId, isNull);
    });

    test('a list loaded elsewhere (a push) keeps the outline', () async {
      answer(Right(first));
      markAnswers(const Right(unit));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open(highlight: 2);

      changes.add(
        _snap([_n(7, minute: 9), _n(1, minute: 5), _n(2)], loadedMinute: 5),
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.highlightId, 2);
      expect(cubit.state.newItems.map((n) => n.id), [7, 1, 2]);
    });

    group('a second tap while the page is open', () {
      test('runs the flow again for another id', () async {
        answer(Right(first));
        markAnswers(const Right(unit));
        final cubit = build();
        addTearDown(cubit.close);
        await cubit.open(highlight: 2);

        answer(Right(_snap([_n(1, minute: 5), _n(2, read: true), _n(4)])));
        requests.add(4);
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.highlightId, 4);
        verify(() => mark(const MarkNotificationReadParams(4))).called(1);
        // The tray is cleared again for the new push (FR-007a).
        verify(() => clear(const NoParams())).called(2);
      });

      test('the same id again outlines it again', () async {
        answer(Right(first));
        markAnswers(const Right(unit));
        final cubit = build();
        addTearDown(cubit.close);
        await cubit.open(highlight: 3);

        requests.add(3);
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.highlightId, 3);
        verify(() => load(any())).called(2);
      });

      test('with no id reloads with nothing outlined', () async {
        answer(Right(first));
        final cubit = build();
        addTearDown(cubit.close);
        await cubit.open(highlight: 3);
        expect(cubit.state.highlightId, 3);

        requests.add(null);
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.highlightId, isNull);
        expect(cubit.state.view, NotificationsListView.content);
      });

      test('several in a row end with the last one outlined, whatever order '
          'the answers come in', () async {
        final slow = Completer<Either<Failure, NotificationsSnapshot>>();
        final queue = [
          // The open's own load.
          Future.value(Right<Failure, NotificationsSnapshot>(first)),
          // The first request is slow...
          slow.future,
        ];
        when(() => load(any())).thenAnswer((_) {
          if (queue.isNotEmpty) return queue.removeAt(0);
          return Future.value(
            Right<Failure, NotificationsSnapshot>(
              _snap([
                _n(1, minute: 5),
                _n(2),
                _n(3, read: true),
                _n(4, minute: 2),
              ]),
            ),
          );
        });
        markAnswers(const Right(unit));
        final cubit = build();
        addTearDown(cubit.close);
        await cubit.open();

        requests.add(2);
        await Future<void>.delayed(Duration.zero);
        // ... and the second one overtakes it.
        requests.add(4);
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.highlightId, 4);

        slow.complete(Right(first));
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.highlightId, 4);
        verify(() => mark(const MarkNotificationReadParams(4))).called(1);
        verifyNever(() => mark(const MarkNotificationReadParams(2)));
      });

      test('after the cubit is closed a request does nothing', () async {
        answer(Right(first));
        final cubit = build();
        await cubit.open();
        await cubit.close();
        clearInteractions(load);

        requests.add(2);
        await Future<void>.delayed(Duration.zero);

        verifyNever(() => load(any()));
      });
    });

    test('toString says only whether a row is outlined', () async {
      answer(Right(first));
      markAnswers(const Right(unit));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open(highlight: 2);

      final text = cubit.state.toString();

      expect(text, contains('highlight: true'));
      expect(text, isNot(contains('Secret')));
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
