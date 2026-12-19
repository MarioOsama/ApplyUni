import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_store.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_unread_count_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements NotificationsRepository {}

AppNotification _n(int id, {bool read = false}) =>
    AppNotification(id: id, title: 't', body: 'b', isRead: read);

void main() {
  late _MockRepository repository;
  late NotificationsStore store;
  late WatchUnreadCountUseCase useCase;

  void answer(List<AppNotification> items) => when(
    () => repository.load(),
  ).thenAnswer((_) async => Right(items));

  // The count the use case reports, from the first event on.
  List<int?> follow() {
    final seen = <int?>[];
    final subscription = useCase(const NoParams()).listen(seen.add);
    addTearDown(subscription.cancel);
    return seen;
  }

  setUp(() {
    repository = _MockRepository();
    store = NotificationsStore(repository: repository);
    useCase = WatchUnreadCountUseCase(store);
  });

  tearDown(() => store.dispose());

  test(
    'starts with the count the store holds now: null before a load',
    () async {
      final seen = follow();
      await pumpEventQueue();

      expect(useCase.current, isNull);
      expect(seen, [null]);
    },
  );

  test(
    "current is the store's count, so a cubit can seed its state",
    () async {
      answer([_n(1), _n(2, read: true), _n(3)]);
      await store.refresh();

      expect(useCase.current, 2);
      final seen = follow();
      await pumpEventQueue();
      expect(seen, [2]);
    },
  );

  test('follows a load, a read mark and a rollback', () async {
    answer([_n(1), _n(2), _n(3)]);
    final seen = follow();
    await store.refresh();
    await pumpEventQueue();
    expect(seen, [null, 3]);

    store.markReadOptimistic(1);
    await pumpEventQueue();
    expect(seen.last, 2);

    store.rollbackRead(1);
    await pumpEventQueue();
    expect(seen.last, 3);

    store
      ..markReadOptimistic(1)
      ..confirmRead(1);
    await pumpEventQueue();
    expect(seen.last, 2);
  });

  test('a load in flight and a repeated count are not repeated', () async {
    answer([_n(1), _n(2)]);
    await store.refresh();
    final seen = follow();
    await pumpEventQueue();

    // `loading` and the same list again leave the count as it was.
    await store.refresh(force: true);
    await pumpEventQueue();

    expect(seen, [2]);
  });

  test('a failed refresh keeps the last count (FR-015)', () async {
    answer([_n(1), _n(2)]);
    await store.refresh();
    final seen = follow();
    when(
      () => repository.load(),
    ).thenAnswer((_) async => const Left(Failure.network()));

    await store.refresh(force: true);
    await pumpEventQueue();

    expect(useCase.current, 2);
    expect(seen, [2]);
  });

  test('a failed first load leaves no count', () async {
    when(
      () => repository.load(),
    ).thenAnswer((_) async => const Left(Failure.network()));
    final seen = follow();

    await store.refresh();
    await pumpEventQueue();

    expect(seen, [null]);
  });

  test('signing out clears the store: no count', () async {
    answer([_n(1)]);
    await store.refresh();
    final seen = follow();

    store.clear();
    await pumpEventQueue();

    expect(seen, [1, null]);
  });

  test('stops listening to the store when the listener cancels', () async {
    answer([_n(1)]);
    final subscription = useCase(const NoParams()).listen((_) {});
    await subscription.cancel();

    expect(store.changes.isBroadcast, isTrue);
    // No listener left: a change is not delivered anywhere (no error).
    await store.refresh();
  });
}
