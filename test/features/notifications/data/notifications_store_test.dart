import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_store.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements NotificationsRepository {}

AppNotification _n(int id, {bool read = false}) =>
    AppNotification(id: id, title: 'Secret title $id', body: 'b', isRead: read);

void main() {
  late _MockRepository repository;
  late DateTime now;
  late NotificationsStore store;

  void answer(List<AppNotification> items) => when(
    () => repository.load(),
  ).thenAnswer((_) async => Right(items));

  setUp(() {
    repository = _MockRepository();
    now = DateTime(2026, 12, 3, 10);
    store = NotificationsStore(repository: repository, clock: () => now);
  });

  tearDown(() => store.dispose());

  group('refresh', () {
    test('starts empty: no items, no count, idle', () {
      expect(store.current, const NotificationsSnapshot());
      expect(store.current.unreadCount, isNull);
      expect(store.current.status, NotificationsLoadStatus.idle);
    });

    test('loads the list and keeps the server order', () async {
      answer([_n(3), _n(1, read: true), _n(2)]);

      await store.refresh();

      expect(store.current.items!.map((n) => n.id), [3, 1, 2]);
      expect(store.current.status, NotificationsLoadStatus.idle);
      expect(store.current.loadedAt, now);
      expect(store.current.unreadCount, 2);
    });

    test('tells the listeners: loading, then the list', () async {
      answer([_n(1)]);
      final seen = <NotificationsLoadStatus>[];
      final sub = store.changes.listen((s) => seen.add(s.status));

      await store.refresh();
      await pumpEventQueue();
      await sub.cancel();

      expect(seen, [
        NotificationsLoadStatus.loading,
        NotificationsLoadStatus.idle,
      ]);
    });

    test('an empty list is a loaded list with a count of zero', () async {
      answer([]);
      await store.refresh();
      expect(store.current.items, isEmpty);
      expect(store.current.unreadCount, 0);
    });

    test('concurrent calls share one request, forced or not', () async {
      final completer = Completer<Either<Failure, List<AppNotification>>>();
      when(() => repository.load()).thenAnswer((_) => completer.future);

      final first = store.refresh();
      final second = store.refresh();
      final third = store.refresh(force: true);
      expect(store.current.status, NotificationsLoadStatus.loading);
      completer.complete(Right([_n(1)]));
      await Future.wait([first, second, third]);

      verify(() => repository.load()).called(1);
      expect(store.current.items, hasLength(1));
    });

    test('a call within 30 s of the last success is skipped', () async {
      answer([_n(1)]);
      await store.refresh();

      now = now.add(const Duration(seconds: 29));
      await store.refresh();

      verify(() => repository.load()).called(1);
    });

    test('a call 30 s after the last success loads again', () async {
      answer([_n(1)]);
      await store.refresh();

      now = now.add(const Duration(seconds: 30));
      await store.refresh();

      verify(() => repository.load()).called(2);
    });

    test('force loads again within 30 s', () async {
      answer([_n(1)]);
      await store.refresh();

      await store.refresh(force: true);

      verify(() => repository.load()).called(2);
    });

    test('a failure keeps the previous items and the throttle clock, and '
        'exposes the failure', () async {
      answer([_n(1), _n(2)]);
      await store.refresh();
      final loadedAt = store.current.loadedAt;
      when(() => repository.load()).thenAnswer(
        (_) async => const Left(Failure.network()),
      );

      now = now.add(const Duration(minutes: 5));
      await store.refresh();

      expect(store.current.status, NotificationsLoadStatus.failure);
      expect(store.current.failure, isA<NetworkFailure>());
      expect(store.current.items, hasLength(2));
      expect(store.current.unreadCount, 2);
      expect(store.current.loadedAt, loadedAt);
    });

    test('a failure with nothing loaded leaves items null', () async {
      when(() => repository.load()).thenAnswer(
        (_) async => const Left(Failure.timeout()),
      );

      await store.refresh();

      expect(store.current.items, isNull);
      expect(store.current.unreadCount, isNull);
      expect(store.current.failure, isA<TimeoutFailure>());
    });

    test('a failed refresh is retried at once (no throttle) and a success '
        'clears the failure', () async {
      when(() => repository.load()).thenAnswer(
        (_) async => const Left(Failure.network()),
      );
      await store.refresh();
      answer([_n(1)]);

      await store.refresh();

      expect(store.current.status, NotificationsLoadStatus.idle);
      expect(store.current.failure, isNull);
      expect(store.current.items, hasLength(1));
    });

    test('a refresh after a failure with old items: a loading state keeps '
        'the items but drops the old failure', () async {
      answer([_n(1)]);
      await store.refresh();
      when(() => repository.load()).thenAnswer(
        (_) async => const Left(Failure.network()),
      );
      await store.refresh(force: true);
      final completer = Completer<Either<Failure, List<AppNotification>>>();
      when(() => repository.load()).thenAnswer((_) => completer.future);

      final pending = store.refresh(force: true);

      expect(store.current.status, NotificationsLoadStatus.loading);
      expect(store.current.failure, isNull);
      expect(store.current.items, hasLength(1));
      completer.complete(Right([_n(1)]));
      await pending;
    });
  });

  group('optimistic reads', () {
    setUp(() async {
      answer([_n(1), _n(2), _n(3, read: true)]);
      await store.refresh();
    });

    test('markReadOptimistic drops the count at once and leaves the item '
        'unread', () {
      store.markReadOptimistic(1);

      expect(store.current.unreadCount, 1);
      expect(store.current.pendingReads, {1});
      expect(store.current.items!.first.isRead, isFalse);
    });

    test('confirmRead makes the item read for good and keeps the count', () {
      store
        ..markReadOptimistic(1)
        ..confirmRead(1);

      expect(store.current.pendingReads, isEmpty);
      expect(store.current.items!.first.isRead, isTrue);
      expect(store.current.unreadCount, 1);
    });

    test('rollbackRead gives the count back and leaves the item unread', () {
      store
        ..markReadOptimistic(1)
        ..rollbackRead(1);

      expect(store.current.pendingReads, isEmpty);
      expect(store.current.items!.first.isRead, isFalse);
      expect(store.current.unreadCount, 2);
    });

    test('marking the same id twice, or a read item, keeps the count '
        'right', () {
      store
        ..markReadOptimistic(1)
        ..markReadOptimistic(1)
        ..markReadOptimistic(3);

      expect(store.current.unreadCount, 1);
      store.confirmRead(3);
      expect(store.current.unreadCount, 1);
    });

    test('rollback or confirm of an id that was never pending changes '
        'nothing', () async {
      final seen = <NotificationsSnapshot>[];
      final sub = store.changes.listen(seen.add);

      store
        ..rollbackRead(99)
        ..confirmRead(99);
      await pumpEventQueue();
      await sub.cancel();

      expect(seen, isEmpty);
    });

    test('a refresh while a read is pending keeps it pending', () async {
      store.markReadOptimistic(2);
      // The server's list may not show the read yet.
      answer([_n(1), _n(2), _n(3, read: true)]);

      await store.refresh(force: true);

      expect(store.current.pendingReads, {2});
      expect(store.current.unreadCount, 1);
    });

    test('listeners hear each step', () async {
      final counts = <int?>[];
      final sub = store.changes.listen((s) => counts.add(s.unreadCount));

      store
        ..markReadOptimistic(1)
        ..rollbackRead(1)
        ..markReadOptimistic(1)
        ..confirmRead(1);
      await pumpEventQueue();
      await sub.cancel();

      expect(counts, [1, 2, 1, 1]);
    });
  });

  group('clear', () {
    test('drops the items, the pending reads and the failure', () async {
      answer([_n(1)]);
      await store.refresh();
      store
        ..markReadOptimistic(1)
        ..clear();

      expect(store.current, const NotificationsSnapshot());
      expect(store.current.unreadCount, isNull);
    });

    test(
      'a load in flight when it is called is ignored when it ends',
      () async {
        final completer = Completer<Either<Failure, List<AppNotification>>>();
        when(() => repository.load()).thenAnswer((_) => completer.future);
        final pending = store.refresh();

        store.clear();
        completer.complete(Right([_n(1)]));
        await pending;

        expect(store.current, const NotificationsSnapshot());
      },
    );

    test('the next refresh after it loads without the throttle', () async {
      answer([_n(1)]);
      await store.refresh();
      store.clear();

      await store.refresh();

      verify(() => repository.load()).called(2);
      expect(store.current.items, hasLength(1));
    });

    test('a read confirmed after it does not bring a list back', () async {
      answer([_n(1)]);
      await store.refresh();
      store
        ..markReadOptimistic(1)
        ..clear()
        ..confirmRead(1);

      expect(store.current, const NotificationsSnapshot());
    });
  });

  group('NotificationsSnapshot', () {
    test('toString prints counts and the failure type, never content', () {
      final snapshot = NotificationsSnapshot(
        items: [_n(1)],
        pendingReads: const {1},
        failure: const Failure.server(statusCode: 500, message: 'secret'),
      );

      final text = snapshot.toString();

      expect(text, contains('items: 1'));
      expect(text, contains('pending: 1'));
      expect(text, contains('ServerFailure'));
      expect(text, isNot(contains('Secret')));
      expect(text, isNot(contains('secret')));
    });

    test('copyWith keeps what it is not given, and clearFailure drops the '
        'failure', () {
      final snapshot = NotificationsSnapshot(
        items: [_n(1)],
        failure: const Failure.network(),
        status: NotificationsLoadStatus.failure,
      );

      expect(snapshot.copyWith(pendingReads: const {1}).failure, isNotNull);
      expect(snapshot.copyWith(clearFailure: true).failure, isNull);
      expect(snapshot.copyWith(clearFailure: true).items, hasLength(1));
    });
  });
}
