import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/clear_delivered_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/get_notification_permission_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/turn_on_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoad extends Mock implements LoadNotificationsUseCase {}

class _MockWatch extends Mock implements WatchNotificationsUseCase {}

class _MockMark extends Mock implements MarkNotificationReadUseCase {}

class _MockClear extends Mock implements ClearDeliveredNotificationsUseCase {}

class _MockGet extends Mock implements GetNotificationPermissionUseCase {}

class _MockTurnOn extends Mock implements TurnOnNotificationsUseCase {}

AppNotification _n(int id, {bool read = false}) => AppNotification(
  id: id,
  title: 'Secret title $id',
  body: 'Secret body $id',
  sentAt: DateTime(2026, 12, 3, 10),
  isRead: read,
);

NotificationsSnapshot _snap(List<AppNotification> items) =>
    NotificationsSnapshot(items: items, loadedAt: DateTime(2026, 12, 3, 11));

/// N.7's flag on the list's state (spec 008 US4, T051): read when the list
/// opens and on resume, set by the phone's permission, cleared by "Turn on",
/// and kept across every reload.
void main() {
  late _MockLoad load;
  late _MockGet getPermission;
  late _MockTurnOn turnOn;
  late StreamController<NotificationsSnapshot> changes;
  var permission = NotificationPermission.granted;

  setUpAll(() {
    registerFallbackValue(const LoadNotificationsParams());
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    permission = NotificationPermission.granted;
    load = _MockLoad();
    getPermission = _MockGet();
    turnOn = _MockTurnOn();
    final watch = _MockWatch();
    final clear = _MockClear();
    changes = StreamController<NotificationsSnapshot>.broadcast();
    when(() => watch(const NoParams())).thenAnswer((_) => changes.stream);
    when(
      () => clear(const NoParams()),
    ).thenAnswer((_) async => const Right(unit));
    when(() => load(any())).thenAnswer((_) async => Right(_snap([_n(1)])));
    when(() => getPermission(const NoParams())).thenAnswer(
      (_) async => Right(permission),
    );
    when(() => turnOn(const NoParams())).thenAnswer(
      (_) async => Right(permission),
    );
    cubit = NotificationsListCubit(
      loadNotifications: load,
      watchNotifications: watch,
      markNotificationRead: _MockMark(),
      clearDeliveredNotifications: clear,
      getPermission: getPermission,
      turnOnNotifications: turnOn,
    );
  });

  tearDown(() async {
    await cubit.close();
    await changes.close();
  });

  group('reading it', () {
    test(
      'on open, notifications off: the flag is set, beside the load',
      () async {
        permission = NotificationPermission.deniedSettingsOnly;

        await cubit.open();
        await pumpEventQueue();

        expect(cubit.state.notificationsOff, isTrue);
        expect(cubit.state.view, NotificationsListView.content);
      },
    );

    for (final denied in [
      NotificationPermission.notDetermined,
      NotificationPermission.deniedCanAsk,
      NotificationPermission.deniedSettingsOnly,
    ]) {
      test('$denied reads as off', () async {
        permission = denied;

        await cubit.refreshPermission();

        expect(cubit.state.notificationsOff, isTrue);
      });
    }

    test('granted: the flag stays false', () async {
      await cubit.open();
      await pumpEventQueue();

      expect(cubit.state.notificationsOff, isFalse);
    });

    test(
      'a status that changes shows and hides it (resume after Settings)',
      () async {
        await cubit.open();
        permission = NotificationPermission.deniedSettingsOnly;
        await cubit.refreshPermission();
        expect(cubit.state.notificationsOff, isTrue);

        permission = NotificationPermission.granted;
        await cubit.refreshPermission();
        expect(cubit.state.notificationsOff, isFalse);
      },
    );

    test('the same answer emits nothing', () async {
      await cubit.open();
      final seen = <NotificationsListState>[];
      final sub = cubit.stream.listen(seen.add);
      addTearDown(sub.cancel);

      await cubit.refreshPermission();
      await cubit.refreshPermission();

      expect(seen, isEmpty);
    });

    test('the list does not wait for the phone: a slow read leaves the rows '
        'on screen first', () async {
      final slow = Completer<Either<Failure, NotificationPermission>>();
      when(() => getPermission(const NoParams())).thenAnswer(
        (_) => slow.future,
      );

      await cubit.open();

      expect(cubit.state.view, NotificationsListView.content);
      expect(cubit.state.notificationsOff, isFalse);
      slow.complete(const Right(NotificationPermission.deniedSettingsOnly));
      await pumpEventQueue();
      expect(cubit.state.notificationsOff, isTrue);
      expect(cubit.state.view, NotificationsListView.content);
    });

    test('an older, slower read does not overwrite a newer one', () async {
      final first = Completer<Either<Failure, NotificationPermission>>();
      var calls = 0;
      when(() => getPermission(const NoParams())).thenAnswer((_) {
        calls++;
        return calls == 1
            ? first.future
            : Future.value(
                const Right(NotificationPermission.deniedSettingsOnly),
              );
      });

      final older = cubit.refreshPermission();
      await cubit.refreshPermission();
      expect(cubit.state.notificationsOff, isTrue);
      first.complete(const Right(NotificationPermission.granted));
      await older;

      expect(cubit.state.notificationsOff, isTrue);
    });

    test('a read after close emits nothing', () async {
      final slow = Completer<Either<Failure, NotificationPermission>>();
      when(() => getPermission(const NoParams())).thenAnswer(
        (_) => slow.future,
      );
      final pending = cubit.refreshPermission();
      await cubit.close();

      slow.complete(const Right(NotificationPermission.deniedSettingsOnly));
      await pending;

      expect(cubit.state.notificationsOff, isFalse);
    });

    test(
      'without the permission use cases the list never reports "off"',
      () async {
        final plain = NotificationsListCubit(
          loadNotifications: load,
          watchNotifications: _watchOf(changes),
          markNotificationRead: _MockMark(),
          clearDeliveredNotifications: _clearer(),
        );
        addTearDown(plain.close);

        await plain.open();
        await plain.refreshPermission();
        await plain.turnOn();

        expect(plain.state.notificationsOff, isFalse);
      },
    );
  });

  group('it survives every view', () {
    Future<void> offThen(Future<void> Function() act) async {
      permission = NotificationPermission.deniedSettingsOnly;
      await cubit.open();
      await pumpEventQueue();
      expect(cubit.state.notificationsOff, isTrue);
      await act();
      expect(cubit.state.notificationsOff, isTrue);
    }

    test('the empty list', () async {
      when(() => load(any())).thenAnswer((_) async => Right(_snap([])));

      await offThen(() async {});

      expect(cubit.state.view, NotificationsListView.empty);
    });

    test('an error, and the offline view', () async {
      when(
        () => load(any()),
      ).thenAnswer((_) async => const Left(Failure.timeout()));
      await offThen(() async {});
      expect(cubit.state.view, NotificationsListView.error);

      when(
        () => load(any()),
      ).thenAnswer((_) async => const Left(Failure.network()));
      await cubit.tryAgain();
      expect(cubit.state.view, NotificationsListView.offline);
      expect(cubit.state.notificationsOff, isTrue);
    });

    test('a pull, a second open and a push', () async {
      await offThen(() async {});

      await cubit.refresh();
      expect(cubit.state.notificationsOff, isTrue);

      await cubit.open();
      await pumpEventQueue();
      expect(cubit.state.notificationsOff, isTrue);

      changes.add(
        NotificationsSnapshot(
          items: [_n(1), _n(2)],
          loadedAt: DateTime(2026, 12, 3, 12),
        ),
      );
      await pumpEventQueue();
      expect(cubit.state.newItems, hasLength(2));
      expect(cubit.state.notificationsOff, isTrue);
    });

    test('the loading view of a reopen', () async {
      await offThen(() async {});
      final states = <NotificationsListState>[];
      final sub = cubit.stream.listen(states.add);
      addTearDown(sub.cancel);

      await cubit.open();
      await pumpEventQueue();

      expect(states.first.view, NotificationsListView.loading);
      expect(states.every((s) => s.notificationsOff), isTrue);
    });
  });

  group('Turn on', () {
    test('asking and being allowed hides the banner at once', () async {
      permission = NotificationPermission.notDetermined;
      await cubit.open();
      await pumpEventQueue();
      expect(cubit.state.notificationsOff, isTrue);
      when(() => turnOn(const NoParams())).thenAnswer(
        (_) async => const Right(NotificationPermission.granted),
      );

      await cubit.turnOn();

      expect(cubit.state.notificationsOff, isFalse);
      verify(() => turnOn(const NoParams())).called(1);
    });

    test('asking and being refused leaves it', () async {
      permission = NotificationPermission.notDetermined;
      await cubit.open();
      await pumpEventQueue();
      when(() => turnOn(const NoParams())).thenAnswer(
        (_) async => const Right(NotificationPermission.deniedCanAsk),
      );

      await cubit.turnOn();

      expect(cubit.state.notificationsOff, isTrue);
    });

    test('Settings opened: the banner stays until the resume reads the new '
        'status', () async {
      permission = NotificationPermission.deniedSettingsOnly;
      await cubit.open();
      await pumpEventQueue();

      await cubit.turnOn();
      expect(cubit.state.notificationsOff, isTrue);

      // The student allowed it in Settings and came back.
      permission = NotificationPermission.granted;
      await cubit.refreshPermission();
      expect(cubit.state.notificationsOff, isFalse);
    });

    test('a read that was running when it was tapped does not overwrite its '
        'answer', () async {
      final slow = Completer<Either<Failure, NotificationPermission>>();
      when(() => getPermission(const NoParams())).thenAnswer(
        (_) => slow.future,
      );
      final read = cubit.refreshPermission();
      when(() => turnOn(const NoParams())).thenAnswer(
        (_) async => const Right(NotificationPermission.granted),
      );

      await cubit.turnOn();
      slow.complete(const Right(NotificationPermission.deniedSettingsOnly));
      await read;

      expect(cubit.state.notificationsOff, isFalse);
    });
  });

  test(
    'toString says whether it is off and nothing else of the status',
    () async {
      permission = NotificationPermission.deniedSettingsOnly;
      await cubit.open();
      await pumpEventQueue();

      final text = cubit.state.toString();

      expect(text, contains('off: true'));
      expect(text, isNot(contains('Secret')));
    },
  );
}

late NotificationsListCubit cubit;

WatchNotificationsUseCase _watchOf(
  StreamController<NotificationsSnapshot> changes,
) {
  final watch = _MockWatch();
  when(() => watch(const NoParams())).thenAnswer((_) => changes.stream);
  return watch;
}

ClearDeliveredNotificationsUseCase _clearer() {
  final clear = _MockClear();
  when(
    () => clear(const NoParams()),
  ).thenAnswer((_) async => const Right(unit));
  return clear;
}
