import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockFeed extends Mock implements NotificationsFeed {}

void main() {
  late _MockFeed feed;
  late LoadNotificationsUseCase useCase;

  const item = AppNotification(id: 1, title: 't', body: 'b');
  final loaded = NotificationsSnapshot(
    items: const [item],
    loadedAt: DateTime(2026, 12, 3),
  );

  setUp(() {
    feed = _MockFeed();
    useCase = LoadNotificationsUseCase(feed);
    when(
      () => feed.refresh(force: any(named: 'force')),
    ).thenAnswer((_) async {});
  });

  test('is not forced by default', () {
    expect(const LoadNotificationsParams().force, isFalse);
    expect(const LoadNotificationsParams(), const LoadNotificationsParams());
  });

  test(
    'refreshes the feed with force false and returns its snapshot',
    () async {
      when(() => feed.current).thenReturn(loaded);

      final result = await useCase(const LoadNotificationsParams());

      expect(result, Right<Failure, NotificationsSnapshot>(loaded));
      verify(() => feed.refresh()).called(1);
    },
  );

  test('passes force through, and reads the snapshot after the load', () async {
    var done = false;
    when(() => feed.refresh(force: true)).thenAnswer((_) async => done = true);
    when(
      () => feed.current,
    ).thenAnswer((_) => done ? loaded : const NotificationsSnapshot());

    final result = await useCase(const LoadNotificationsParams(force: true));

    expect(result, Right<Failure, NotificationsSnapshot>(loaded));
    verify(() => feed.refresh(force: true)).called(1);
  });

  test('returns an empty list as a success', () async {
    final empty = NotificationsSnapshot(items: const [], loadedAt: DateTime(1));
    when(() => feed.current).thenReturn(empty);

    final result = await useCase(const LoadNotificationsParams());

    expect(result, Right<Failure, NotificationsSnapshot>(empty));
  });

  test('returns the failure, even when old items are kept', () async {
    when(() => feed.current).thenReturn(
      loaded.copyWith(
        status: NotificationsLoadStatus.failure,
        failure: const Failure.network(),
      ),
    );

    final result = await useCase(const LoadNotificationsParams(force: true));

    expect(
      result,
      const Left<Failure, NotificationsSnapshot>(Failure.network()),
    );
  });

  test('returns an unknown failure when the store has neither', () async {
    when(() => feed.current).thenReturn(
      const NotificationsSnapshot(status: NotificationsLoadStatus.failure),
    );

    expect(
      await useCase(const LoadNotificationsParams()),
      const Left<Failure, NotificationsSnapshot>(Failure.unknown()),
    );
  });

  test(
    'has nothing to show when the store was cleared during the load',
    () async {
      when(() => feed.current).thenReturn(const NotificationsSnapshot());

      expect(
        await useCase(const LoadNotificationsParams()),
        const Left<Failure, NotificationsSnapshot>(Failure.unknown()),
      );
    },
  );
}
