import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockFeed extends Mock implements NotificationsFeed {}

class _MockRepository extends Mock implements NotificationsRepository {}

void main() {
  late _MockFeed feed;
  late _MockRepository repository;
  late MarkNotificationReadUseCase useCase;

  setUp(() {
    feed = _MockFeed();
    repository = _MockRepository();
    useCase = MarkNotificationReadUseCase(feed: feed, repository: repository);
  });

  test('params are equal by id', () {
    expect(
      const MarkNotificationReadParams(7),
      const MarkNotificationReadParams(7),
    );
    expect(
      const MarkNotificationReadParams(7),
      isNot(const MarkNotificationReadParams(8)),
    );
  });

  test('counts it read, sends it, then confirms on success', () async {
    when(() => repository.markRead(7)).thenAnswer((_) async => right(unit));

    final result = await useCase(const MarkNotificationReadParams(7));

    expect(result, right<Failure, Unit>(unit));
    verifyInOrder([
      () => feed.markReadOptimistic(7),
      () => repository.markRead(7),
      () => feed.confirmRead(7),
    ]);
    verifyNever(() => feed.rollbackRead(any()));
  });

  for (final failure in <Failure>[
    const Failure.network(),
    const Failure.timeout(),
    const Failure.server(statusCode: 400),
    const Failure.server(statusCode: 500),
    const Failure.unauthorized(),
  ]) {
    test('rolls back and returns ${failure.runtimeType}', () async {
      when(
        () => repository.markRead(7),
      ).thenAnswer((_) async => left(failure));

      final result = await useCase(const MarkNotificationReadParams(7));

      expect(result, left<Failure, Unit>(failure));
      verifyInOrder([
        () => feed.markReadOptimistic(7),
        () => repository.markRead(7),
        () => feed.rollbackRead(7),
      ]);
      verifyNever(() => feed.confirmRead(any()));
    });
  }
}
