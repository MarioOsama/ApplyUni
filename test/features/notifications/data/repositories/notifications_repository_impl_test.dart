import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/models/notification_model.dart';
import 'package:apply_uni_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fixture.dart';
import '../../../../helpers/mocks.dart';

class _MockRemote extends Mock implements NotificationsRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late MockAppLogger logger;
  late NotificationsRepositoryImpl repository;

  NotificationListModel list(String name) => NotificationModel.parseList(
    (fixture('notifications/$name.json')['body']! as Map)['data'],
  );

  setUp(() {
    remote = _MockRemote();
    logger = MockAppLogger();
    repository = NotificationsRepositoryImpl(remote: remote, logger: logger);
  });

  List<AppNotification> items(Either<Failure, List<AppNotification>> result) =>
      result.getOrElse((_) => fail('expected a list, got $result'));

  Failure failure(Either<Failure, Object?> result) =>
      result.getLeft().getOrElse(() => fail('expected a failure'));

  group('load', () {
    test('ok: the entities, in the order the server sent them', () async {
      when(() => remote.list()).thenAnswer(
        (_) async => list('list_provisional_200'),
      );

      final result = items(await repository.load());

      expect(result.map((n) => n.id), [101, 102, 103, 104, 105]);
      expect(result.first.title, 'Document needed');
      expect(result.first.isRead, isFalse);
    });

    test('ok: skipped items are logged as a number, with no content', () async {
      when(() => remote.list()).thenAnswer(
        (_) async => list('list_provisional_200'),
      );

      await repository.load();

      final logged = verify(() => logger.warning(captureAny())).captured;
      expect(logged, ['Notifications: skipped 2 items']);
    });

    test('empty: a list with no items and nothing logged', () async {
      when(() => remote.list()).thenAnswer((_) async => list('list_empty_200'));

      expect(items(await repository.load()), isEmpty);
      verifyNever(() => logger.warning(any()));
    });

    test('401 → UnauthorizedFailure', () async {
      when(() => remote.list()).thenThrow(const UnauthorizedException());
      expect(failure(await repository.load()), isA<UnauthorizedFailure>());
    });

    test('400 → ServerFailure(400)', () async {
      when(() => remote.list()).thenThrow(const ServerException(400, 'x'));
      expect(
        failure(await repository.load()),
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 400),
      );
    });

    test('500 → ServerFailure(500)', () async {
      when(() => remote.list()).thenThrow(const ServerException(500, null));
      expect(
        failure(await repository.load()),
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 500),
      );
    });

    test('network → NetworkFailure', () async {
      when(() => remote.list()).thenThrow(const NetworkException());
      expect(failure(await repository.load()), isA<NetworkFailure>());
    });

    test('timeout → TimeoutFailure', () async {
      when(() => remote.list()).thenThrow(const TimeoutException());
      expect(failure(await repository.load()), isA<TimeoutFailure>());
    });

    test('an unreadable reply → UnknownFailure', () async {
      when(() => remote.list()).thenThrow(const ParseException(cause: 'x'));
      expect(failure(await repository.load()), isA<UnknownFailure>());
    });

    test('a cancel or anything else never throws → UnknownFailure', () async {
      when(() => remote.list()).thenThrow(const RequestCancelledException());
      expect(failure(await repository.load()), isA<UnknownFailure>());
      when(() => remote.list()).thenThrow(StateError('boom'));
      expect(failure(await repository.load()), isA<UnknownFailure>());
    });

    test('a failure is logged by exception type only', () async {
      when(() => remote.list()).thenThrow(const ServerException(500, 'secret'));

      await repository.load();

      final logged = verify(() => logger.warning(captureAny())).captured;
      expect(logged, ['Notifications load failed: ServerException']);
    });
  });

  group('markRead', () {
    test('ok → unit', () async {
      when(() => remote.markRead(5)).thenAnswer((_) async {});
      expect(await repository.markRead(5), const Right<Failure, Unit>(unit));
      verify(() => remote.markRead(5)).called(1);
    });

    test('400 not found → ServerFailure(400)', () async {
      when(() => remote.markRead(5)).thenThrow(
        const ServerException(400, 'Notification not found'),
      );
      expect(
        failure(await repository.markRead(5)),
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 400),
      );
    });

    test('401 → UnauthorizedFailure', () async {
      when(() => remote.markRead(5)).thenThrow(const UnauthorizedException());
      expect(failure(await repository.markRead(5)), isA<UnauthorizedFailure>());
    });

    test('500 → ServerFailure(500)', () async {
      when(
        () => remote.markRead(5),
      ).thenThrow(const ServerException(500, null));
      expect(
        failure(await repository.markRead(5)),
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 500),
      );
    });

    test('network → NetworkFailure', () async {
      when(() => remote.markRead(5)).thenThrow(const NetworkException());
      expect(failure(await repository.markRead(5)), isA<NetworkFailure>());
    });

    test('timeout → TimeoutFailure', () async {
      when(() => remote.markRead(5)).thenThrow(const TimeoutException());
      expect(failure(await repository.markRead(5)), isA<TimeoutFailure>());
    });

    test('anything else → UnknownFailure, never thrown', () async {
      when(() => remote.markRead(5)).thenThrow(StateError('boom'));
      expect(failure(await repository.markRead(5)), isA<UnknownFailure>());
    });
  });
}
