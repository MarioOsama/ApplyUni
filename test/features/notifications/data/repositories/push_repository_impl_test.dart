import 'dart:async';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_permission_status.dart';
import 'package:apply_uni_app/features/notifications/data/repositories/push_repository_impl.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_push_messaging_data_source.dart';
import '../../../../helpers/mocks.dart';

class _MockSettings extends Mock implements AppSettingsOpener {}

const _old = 'old-address-secret';
const _fresh = 'fresh-address-secret';
const _three = Duration(seconds: 3);

/// The push repository over the fake push service (spec 008 T036, R7): the
/// address lifecycle with the flag, the 3 s deadline, the refresh event and
/// the rest of the contract. Timing uses `testWidgets` and `tester.pump`.
void main() {
  late FakePushMessagingDataSource source;
  late MockPreferencesService preferences;
  late MockAppLogger logger;
  late _MockSettings settings;
  late List<String> logged;
  late bool storedFlag;
  late bool storedOwed;
  late int flagWrites;
  Exception? flagWriteError;
  late PushRepositoryImpl repository;

  PushRepositoryImpl build({
    TargetPlatform platform = TargetPlatform.android,
  }) => PushRepositoryImpl(
    source: source,
    preferences: preferences,
    logger: logger,
    settings: settings,
    platform: platform,
  );

  setUp(() {
    source = FakePushMessagingDataSource();
    preferences = MockPreferencesService();
    logger = MockAppLogger();
    settings = _MockSettings();
    when(() => settings.canAskNotificationsAgain()).thenAnswer(
      (_) async => true,
    );
    when(() => settings.openNotificationSettings()).thenAnswer((_) async {});
    when(() => preferences.markNotificationsAskedBefore()).thenAnswer(
      (_) async {},
    );
    when(() => preferences.isNotificationsPrePromptShown()).thenAnswer(
      (_) async => false,
    );
    when(() => preferences.markNotificationsPrePromptShown()).thenAnswer(
      (_) async {},
    );
    logged = [];
    storedFlag = false;
    storedOwed = false;
    flagWrites = 0;
    flagWriteError = null;
    when(() => logger.debug(any())).thenAnswer(
      (i) => logged.add(i.positionalArguments.single as String),
    );
    when(() => logger.info(any())).thenAnswer(
      (i) => logged.add(i.positionalArguments.single as String),
    );
    when(() => logger.warning(any())).thenAnswer(
      (i) => logged.add(i.positionalArguments.single as String),
    );
    when(() => preferences.isPushAddressInUse()).thenAnswer(
      (_) async => storedFlag,
    );
    when(
      () => preferences.setPushAddressInUse(value: any(named: 'value')),
    ).thenAnswer((i) async {
      flagWrites++;
      final error = flagWriteError;
      if (error != null) throw error;
      storedFlag = i.namedArguments[#value]! as bool;
    });
    when(() => preferences.isPushCancelOwed()).thenAnswer(
      (_) async => storedOwed,
    );
    when(
      () => preferences.setPushCancelOwed(value: any(named: 'value')),
    ).thenAnswer((i) async {
      storedOwed = i.namedArguments[#value]! as bool;
    });
    repository = build();
  });

  tearDown(() async {
    await repository.dispose();
    await source.dispose();
  });

  // The address must never reach a log.
  void expectNoAddressLogged() {
    for (final line in logged) {
      expect(line, isNot(contains('secret')));
    }
  }

  group('addressForSignIn (R7, SC-006)', () {
    test('flag unset, nothing cached: a fresh address, no cancel', () async {
      source.address = _fresh;

      final address = await repository.addressForSignIn(timeout: _three);

      expect(address, _fresh);
      expect(source.getAddressCalls, 1);
      expect(source.deleteAddressCalls, 0);
      expect(repository.currentAddress(), _fresh);
      expectNoAddressLogged();
    });

    test(
      'flag unset, address cached by an early fetch: no new request',
      () async {
        source.address = _fresh;
        await repository.prefetchAddress();

        final address = await repository.addressForSignIn(timeout: _three);

        expect(address, _fresh);
        expect(source.getAddressCalls, 1);
      },
    );

    test('flag set: the old address is cancelled first, then a new one is '
        'fetched, and the flag is cleared', () async {
      storedFlag = true;
      source
        ..address = _old
        ..addressAfterDelete = _fresh;
      // The old address is cached from an early fetch.
      await repository.prefetchAddress();
      expect(repository.currentAddress(), _old);

      final address = await repository.addressForSignIn(timeout: _three);

      expect(address, _fresh);
      expect(source.deleteAddressCalls, 1);
      expect(storedFlag, isFalse);
      expect(repository.hasPendingCancel, isFalse);
      expect(repository.currentAddress(), _fresh);
      expectNoAddressLogged();
    });

    test('flag set, the cancel fails: no address, never the old one '
        '(FR-030); the flag stays', () async {
      storedFlag = true;
      source
        ..address = _old
        ..deleteAddressError = Exception('offline');
      await repository.prefetchAddress();

      final address = await repository.addressForSignIn(timeout: _three);

      expect(address, isNull);
      expect(storedFlag, isTrue);
      expect(source.getAddressCalls, 1, reason: 'only the early fetch');
      expect(logged, contains(contains('Cancelling the push address failed')));
      expectNoAddressLogged();
    });

    test('the push service has no address: null', () async {
      expect(await repository.addressForSignIn(timeout: _three), isNull);
    });

    test('the push service fails: null, the type is logged', () async {
      source.getAddressError = const FormatException('push down');

      expect(await repository.addressForSignIn(timeout: _three), isNull);
      expect(logged, contains(contains('FormatException')));
    });

    test('an empty address is none', () async {
      source.address = '';

      expect(await repository.addressForSignIn(timeout: _three), isNull);
      expect(repository.currentAddress(), isNull);
    });

    testWidgets('answers in time: the address, before the deadline', (
      tester,
    ) async {
      source
        ..address = _fresh
        ..getAddressDelay = const Duration(seconds: 1);
      String? result;
      var done = false;
      unawaited(
        repository.addressForSignIn(timeout: _three).then((v) {
          result = v;
          done = true;
        }),
      );

      await tester.pump(const Duration(milliseconds: 900));
      expect(done, isFalse);
      await tester.pump(const Duration(milliseconds: 200));

      expect(done, isTrue);
      expect(result, _fresh);
    });

    testWidgets('a slow push service: null at 3 s, and the late address '
        'still fills the cache for the next sign-in', (tester) async {
      source
        ..address = _fresh
        ..getAddressDelay = const Duration(seconds: 5);
      String? result = 'unset';
      var done = false;
      unawaited(
        repository.addressForSignIn(timeout: _three).then((v) {
          result = v;
          done = true;
        }),
      );

      await tester.pump(const Duration(milliseconds: 2900));
      expect(done, isFalse);
      await tester.pump(const Duration(milliseconds: 200));
      expect(done, isTrue);
      expect(result, isNull);
      expect(repository.currentAddress(), isNull);

      await tester.pump(const Duration(seconds: 3));
      expect(repository.currentAddress(), _fresh);
    });

    testWidgets('the bound is one deadline for the cancel and the fetch '
        'together', (tester) async {
      storedFlag = true;
      source
        ..address = _old
        ..addressAfterDelete = _fresh
        ..deleteAddressDelay = const Duration(seconds: 2)
        ..getAddressDelay = const Duration(seconds: 2);
      String? result = 'unset';
      var done = false;
      unawaited(
        repository.addressForSignIn(timeout: _three).then((v) {
          result = v;
          done = true;
        }),
      );

      await tester.pump(const Duration(milliseconds: 3100));

      expect(done, isTrue, reason: '2 s + 2 s is over the 3 s deadline');
      expect(result, isNull);
      // The work goes on: the flag is cleared once the cancel succeeded.
      await tester.pump(const Duration(seconds: 3));
      expect(storedFlag, isFalse);
    });
  });

  group('the flag', () {
    test('markAddressInUse sets "in use", in memory and stored, and owes '
        'nothing (an expiry keeps its address, FR-031)', () async {
      expect(repository.hasPendingCancel, isFalse);

      await repository.markAddressInUse();

      expect(storedFlag, isTrue);
      expect(repository.hasPendingCancel, isFalse);
      expect(storedOwed, isFalse);
    });

    test('a failed write is logged by type and does not throw', () async {
      flagWriteError = const CacheException();

      await repository.markAddressInUse();

      expect(logged, contains(contains('CacheException')));
    });

    test(
      'prepare reads the stored "cancel owed" flag, so hasPendingCancel is '
      'right; "in use" alone is not a debt',
      () async {
        storedFlag = true;
        await repository.prepare();
        expect(repository.hasPendingCancel, isFalse);

        storedOwed = true;
        await repository.prepare();
        expect(repository.hasPendingCancel, isTrue);
      },
    );
  });

  group('prefetchAddress (R7, "Early fetch")', () {
    test('caches the address and sends nothing', () async {
      source.address = _fresh;

      await repository.prefetchAddress();

      expect(repository.currentAddress(), _fresh);
      expect(flagWrites, 0);
      expect(logged, contains('Push address present: yes'));
      expectNoAddressLogged();
    });

    test('does nothing when an address is cached', () async {
      source.address = _fresh;
      await repository.prefetchAddress();
      await repository.prefetchAddress();

      expect(source.getAddressCalls, 1);
    });

    test('no address yet: nothing cached, the next call asks again', () async {
      await repository.prefetchAddress();
      source.address = _fresh;
      await repository.prefetchAddress();

      expect(source.getAddressCalls, 2);
      expect(repository.currentAddress(), _fresh);
    });

    test('a failure is logged by type and does not throw', () async {
      source.getAddressError = const FormatException('push down');

      await repository.prefetchAddress();

      expect(repository.currentAddress(), isNull);
      expect(logged, contains(contains('FormatException')));
    });

    testWidgets('a prefetch and a sign-in share one request', (tester) async {
      source
        ..address = _fresh
        ..getAddressDelay = const Duration(seconds: 1);
      unawaited(repository.prefetchAddress());
      String? result;
      unawaited(
        repository.addressForSignIn(timeout: _three).then((v) => result = v),
      );

      await tester.pump(const Duration(seconds: 2));

      expect(source.getAddressCalls, 1);
      expect(result, _fresh);
    });
  });

  group('the address refreshed by the push service', () {
    test('updates the cache only: no flag change, no request', () async {
      storedFlag = true;
      storedOwed = true;
      await repository.prepare();
      source.address = _old;
      await repository.prefetchAddress();

      source.emitAddressRefresh(_fresh);
      await pumpEventQueue();

      expect(repository.currentAddress(), _fresh);
      expect(repository.hasPendingCancel, isTrue);
      expect(flagWrites, 0);
      expect(source.deleteAddressCalls, 0);
    });

    test('is ignored before prepare, and an empty one is ignored', () async {
      source.emitAddressRefresh(_fresh);
      await pumpEventQueue();
      expect(repository.currentAddress(), isNull);

      await repository.prepare();
      source.emitAddressRefresh('');
      await pumpEventQueue();
      expect(repository.currentAddress(), isNull);
    });
  });

  group('releaseAddress and cancelPendingAddress', () {
    for (final name in ['releaseAddress', 'cancelPendingAddress']) {
      Future<void> run() => name == 'releaseAddress'
          ? repository.releaseAddress()
          : repository.cancelPendingAddress();

      test(
        '$name: cancels, clears the flag and fetches a new address',
        () async {
          storedFlag = true;
          storedOwed = true;
          await repository.prepare();
          source
            ..address = _old
            ..addressAfterDelete = _fresh;
          await repository.prefetchAddress();

          await run();
          await pumpEventQueue();

          expect(source.deleteAddressCalls, 1);
          expect(storedFlag, isFalse);
          expect(storedOwed, isFalse);
          expect(repository.hasPendingCancel, isFalse);
          expect(repository.currentAddress(), _fresh);
          expectNoAddressLogged();
        },
      );

      test(
        '$name: a failed cancel keeps the flag and the retry works',
        () async {
          storedFlag = true;
          storedOwed = true;
          await repository.prepare();
          source.deleteAddressError = Exception('offline');

          await run();

          expect(storedFlag, isTrue);
          expect(storedOwed, isTrue);
          expect(repository.hasPendingCancel, isTrue);
          expect(
            logged,
            contains(contains('Cancelling the push address failed')),
          );

          source
            ..deleteAddressError = null
            ..addressAfterDelete = _fresh;
          await run();
          await pumpEventQueue();

          expect(source.deleteAddressCalls, 2);
          expect(repository.hasPendingCancel, isFalse);
          expect(repository.currentAddress(), _fresh);
        },
      );
    }

    test('releaseAddress writes the debt before it deletes, so a kill in '
        'the middle leaves it owed', () async {
      storedFlag = true;
      source
        ..address = _old
        ..deleteAddressDelay = const Duration(seconds: 5);
      await repository.prefetchAddress();
      var owedWhenDeleting = false;
      source.onDelete = () => owedWhenDeleting = storedOwed;

      unawaited(repository.releaseAddress());
      await pumpEventQueue();

      expect(owedWhenDeleting, isTrue);
      expect(storedFlag, isTrue, reason: 'not cancelled yet');
    });

    test('a failed sign-out delete leaves the debt owed; "in use" is '
        'untouched', () async {
      storedFlag = true;
      source.deleteAddressError = Exception('offline');

      await repository.releaseAddress();

      expect(storedOwed, isTrue);
      expect(repository.hasPendingCancel, isTrue);
      expect(storedFlag, isTrue);
    });

    test('a successful sign-out cancel owes nothing', () async {
      source
        ..address = _old
        ..addressAfterDelete = _fresh;

      await repository.releaseAddress();
      await pumpEventQueue();

      expect(storedOwed, isFalse);
      expect(repository.hasPendingCancel, isFalse);
    });

    test(
      'a sign-in that cancels first clears the debt with the cancel',
      () async {
        storedFlag = true;
        storedOwed = true;
        await repository.prepare();
        source
          ..address = _old
          ..addressAfterDelete = _fresh;

        await repository.addressForSignIn(timeout: _three);

        expect(storedOwed, isFalse);
        expect(repository.hasPendingCancel, isFalse);
      },
    );

    test('a sign-in with nothing in use clears a stale debt without a '
        'cancel', () async {
      storedOwed = true;
      await repository.prepare();
      source.address = _fresh;

      final address = await repository.addressForSignIn(timeout: _three);

      expect(address, _fresh);
      expect(source.deleteAddressCalls, 0);
      expect(storedOwed, isFalse);
    });

    test('a sign-in whose cancel fails leaves the debt owed', () async {
      storedFlag = true;
      storedOwed = true;
      await repository.prepare();
      source.deleteAddressError = Exception('offline');

      expect(await repository.addressForSignIn(timeout: _three), isNull);

      expect(storedOwed, isTrue);
    });

    testWidgets('a sign-in during a sign-out cancel shares it', (tester) async {
      storedFlag = true;
      await repository.prepare();
      source
        ..address = _old
        ..addressAfterDelete = _fresh
        ..deleteAddressDelay = const Duration(seconds: 1);
      await repository.prefetchAddress();
      unawaited(repository.releaseAddress());
      String? result;
      unawaited(
        repository.addressForSignIn(timeout: _three).then((v) => result = v),
      );

      await tester.pump(const Duration(seconds: 2));

      expect(source.deleteAddressCalls, 1);
      expect(result, _fresh);
    });

    testWidgets('a fetch that started before the cancel does not refill the '
        'cache with the cancelled address', (tester) async {
      source
        ..address = _old
        ..addressAfterDelete = _fresh
        ..getAddressDelay = const Duration(seconds: 2);
      unawaited(repository.prefetchAddress());
      await tester.pump(const Duration(milliseconds: 100));
      source.getAddressDelay = null;

      unawaited(repository.releaseAddress());
      await tester.pump(const Duration(seconds: 3));

      expect(repository.currentAddress(), _fresh);
    });
  });

  group('prepare', () {
    test('stops iOS from drawing a push while the app is open', () async {
      await repository.prepare();

      expect(source.foregroundPresentationNoneCalls, 1);
    });

    test('a plugin failure there is logged by type and does not stop the '
        'start-up', () async {
      final repo = PushRepositoryImpl(
        source: _NoPresentationSource(),
        preferences: preferences,
        logger: logger,
      );

      await repo.prepare();

      expect(logged, contains(contains('presentation set-up failed')));
      expect(logged, contains(contains('StateError')));
    });
  });

  group('permission (R15)', () {
    // Every status the plugin reports, on each platform, with Android's
    // "can the system still ask?" both ways. Android before 13 reports
    // authorized (nothing to ask) or denied with "can't ask" (a switch turned
    // off in Settings), so it needs no row of its own.
    const expectations = [
      (
        PushPermissionStatus.authorized,
        TargetPlatform.android,
        true,
        NotificationPermission.granted,
      ),
      (
        PushPermissionStatus.authorized,
        TargetPlatform.android,
        false,
        NotificationPermission.granted,
      ),
      (
        PushPermissionStatus.authorized,
        TargetPlatform.iOS,
        false,
        NotificationPermission.granted,
      ),
      (
        PushPermissionStatus.provisional,
        TargetPlatform.iOS,
        false,
        NotificationPermission.granted,
      ),
      (
        PushPermissionStatus.provisional,
        TargetPlatform.android,
        false,
        NotificationPermission.granted,
      ),
      (
        PushPermissionStatus.notDetermined,
        TargetPlatform.android,
        false,
        NotificationPermission.notDetermined,
      ),
      (
        PushPermissionStatus.notDetermined,
        TargetPlatform.android,
        true,
        NotificationPermission.notDetermined,
      ),
      (
        PushPermissionStatus.notDetermined,
        TargetPlatform.iOS,
        false,
        NotificationPermission.notDetermined,
      ),
      // iOS asks once: refused means Settings, whatever Kotlin would say.
      (
        PushPermissionStatus.denied,
        TargetPlatform.iOS,
        true,
        NotificationPermission.deniedSettingsOnly,
      ),
      (
        PushPermissionStatus.denied,
        TargetPlatform.iOS,
        false,
        NotificationPermission.deniedSettingsOnly,
      ),
      (
        PushPermissionStatus.denied,
        TargetPlatform.android,
        true,
        NotificationPermission.deniedCanAsk,
      ),
      (
        PushPermissionStatus.denied,
        TargetPlatform.android,
        false,
        NotificationPermission.deniedSettingsOnly,
      ),
      (
        PushPermissionStatus.deniedPermanently,
        TargetPlatform.android,
        true,
        NotificationPermission.deniedSettingsOnly,
      ),
      (
        PushPermissionStatus.deniedPermanently,
        TargetPlatform.android,
        false,
        NotificationPermission.deniedSettingsOnly,
      ),
      (
        PushPermissionStatus.deniedPermanently,
        TargetPlatform.iOS,
        false,
        NotificationPermission.deniedSettingsOnly,
      ),
    ];

    for (final (status, platform, canAsk, expected) in expectations) {
      test(
        '$status on $platform (system can ask again: $canAsk) → $expected',
        () async {
          source.permission = status;
          when(() => settings.canAskNotificationsAgain()).thenAnswer(
            (_) async => canAsk,
          );

          expect(await build(platform: platform).status(), expected);
        },
      );
    }

    test('iOS never asks Kotlin whether the system can ask again', () async {
      source.permission = PushPermissionStatus.denied;

      await build(platform: TargetPlatform.iOS).status();

      verifyNever(() => settings.canAskNotificationsAgain());
    });

    test('status() on a failure is granted (no nagging) and logged', () async {
      source.permissionError = Exception('plugin');

      expect(await repository.status(), NotificationPermission.granted);
      expect(logged, contains(contains('Reading the permission failed')));
    });

    test('request() shows the question and maps the answer', () async {
      source
        ..permission = PushPermissionStatus.notDetermined
        ..permissionAfterRequest = PushPermissionStatus.denied;

      expect(await repository.request(), NotificationPermission.deniedCanAsk);
      expect(source.requestPermissionCalls, 1);
    });

    test(
      'request() records "asked before" before the question shows',
      () async {
        var askedBeforeQuestion = false;
        source.permission = PushPermissionStatus.notDetermined;
        when(() => preferences.markNotificationsAskedBefore()).thenAnswer((
          _,
        ) async {
          askedBeforeQuestion = source.requestPermissionCalls == 0;
        });

        await repository.request();

        expect(askedBeforeQuestion, isTrue);
      },
    );

    test('request() after a second refusal reads "settings only"', () async {
      source
        ..permission = PushPermissionStatus.denied
        ..permissionAfterRequest = PushPermissionStatus.deniedPermanently;

      expect(
        await repository.request(),
        NotificationPermission.deniedSettingsOnly,
      );
    });

    test('request() on a failure falls back to the current status', () async {
      source
        ..permission = PushPermissionStatus.notDetermined
        ..permissionError = Exception('plugin');

      expect(await repository.request(), NotificationPermission.granted);
    });

    test('a flag that cannot be saved does not stop the question', () async {
      when(() => preferences.markNotificationsAskedBefore()).thenThrow(
        const CacheException(),
      );
      source.permissionAfterRequest = PushPermissionStatus.authorized;

      expect(await repository.request(), NotificationPermission.granted);
      expect(logged, contains(contains('Saving the asked flag failed')));
    });

    test('openSettings() asks the opener for the notification page', () async {
      await repository.openSettings();

      verify(() => settings.openNotificationSettings()).called(1);
    });

    test('openSettings() never throws', () async {
      when(
        () => settings.openNotificationSettings(),
      ).thenThrow(StateError('x'));

      await repository.openSettings();

      expect(logged, contains(contains('Opening notification settings')));
    });
  });

  group('pre-prompt flag', () {
    test('reads the stored flag', () async {
      expect(await repository.isPrePromptShown(), isFalse);
      when(() => preferences.isNotificationsPrePromptShown()).thenAnswer(
        (_) async => true,
      );
      expect(await repository.isPrePromptShown(), isTrue);
    });

    test('a flag that cannot be read counts as shown', () async {
      when(() => preferences.isNotificationsPrePromptShown()).thenThrow(
        const CacheException(),
      );

      expect(await repository.isPrePromptShown(), isTrue);
      expect(logged, contains(contains('Reading the pre-prompt flag failed')));
    });

    test('marking writes the flag; a failed write is logged', () async {
      await repository.markPrePromptShown();
      verify(() => preferences.markNotificationsPrePromptShown()).called(1);

      when(() => preferences.markNotificationsPrePromptShown()).thenThrow(
        const CacheException(),
      );
      await repository.markPrePromptShown();
      expect(logged, contains(contains('Saving the pre-prompt flag failed')));
    });
  });

  group('messages and taps', () {
    const raw = <String, Object?>{
      'notification': {'title': 'Hello', 'body': 'World'},
      'data': {'notificationId': '102'},
    };

    test('foregroundMessages: raw maps become PushMessages', () async {
      final messages = <PushMessage>[];
      final sub = repository.foregroundMessages.listen(messages.add);
      addTearDown(sub.cancel);

      source.emitForegroundMessage(raw);
      await pumpEventQueue();

      expect(messages, [
        const PushMessage(notificationId: 102, title: 'Hello', body: 'World'),
      ]);
    });

    test('foregroundMessages: a payload the app cannot read still arrives, '
        'with nothing in it (R11)', () async {
      final messages = <PushMessage>[];
      final sub = repository.foregroundMessages.listen(messages.add);
      addTearDown(sub.cancel);

      source
        ..emitForegroundMessage(const {'data': <String, Object?>{}})
        ..emitForegroundMessage(const {
          'notification': 'oops',
          'data': {'notificationId': 'abc'},
        })
        ..emitForegroundMessage(const {
          'notification': {'title': '  ', 'body': 42},
          'data': {'notificationId': '-3'},
        });
      await pumpEventQueue();

      expect(messages, const [PushMessage(), PushMessage(), PushMessage()]);
    });

    test('foregroundMessages: a stream error is logged by type, dropped, and '
        'the stream goes on', () async {
      final raw = StreamController<Map<String, Object?>>();
      addTearDown(raw.close);
      final errorSource = _StreamSource(foreground: raw.stream);
      final repo = PushRepositoryImpl(
        source: errorSource,
        preferences: preferences,
        logger: logger,
      );
      final messages = <PushMessage>[];
      final errors = <Object>[];
      final sub = repo.foregroundMessages.listen(
        messages.add,
        onError: errors.add,
      );
      addTearDown(sub.cancel);

      raw
        ..addError(const NetworkException())
        ..add(const {
          'notification': {'title': 'Hello'},
        });
      await pumpEventQueue();

      expect(errors, isEmpty);
      expect(messages, [const PushMessage(title: 'Hello')]);
      expect(logged, contains(contains('NetworkException')));
      expect(logged.join(), isNot(contains('Hello')));
    });

    test('foregroundMessages: none of the push is logged', () async {
      final sub = repository.foregroundMessages.listen((_) {});
      addTearDown(sub.cancel);

      source.emitForegroundMessage(raw);
      await pumpEventQueue();

      expect(logged.join(), isNot(contains('Hello')));
      expect(logged.join(), isNot(contains('102')));
    });

    test('taps: the notification id of the opened push', () async {
      final taps = <PushTapIntent>[];
      final sub = repository.taps.listen(taps.add);
      addTearDown(sub.cancel);

      source
        ..emitMessageOpened(raw)
        ..emitMessageOpened(const {'data': <String, Object?>{}});
      await pumpEventQueue();

      expect(taps, [
        const PushTapIntent(notificationId: 102),
        const PushTapIntent(),
      ]);
    });

    test('launchTap: the launch push, once', () async {
      source.launchMessage = raw;

      expect(
        await repository.launchTap(),
        const PushTapIntent(notificationId: 102),
      );
      expect(await repository.launchTap(), isNull);
      expect(source.initialMessageCalls, 1);
    });

    // PROVISIONAL (spec 009 R16): the payload is built from the backend
    // guide's description; FCM data values are strings.
    const statusPush = <String, Object?>{
      'data': <String, Object?>{
        'notificationId': '102',
        'contentType': '3',
        'value': '25',
      },
    };
    const statusTap = PushTapIntent(
      notificationId: 102,
      contentType: 3,
      value: '25',
    );

    test('taps carry the status fields (app in the background)', () async {
      final taps = <PushTapIntent>[];
      final sub = repository.taps.listen(taps.add);
      addTearDown(sub.cancel);

      source.emitMessageOpened(statusPush);
      await pumpEventQueue();

      expect(taps, [statusTap]);
      expect(
        taps.single.target,
        const NotificationTarget.applicationStatus(25),
      );
    });

    test(
      'launchTap carries the status fields (app started by the tap)',
      () async {
        source.launchMessage = statusPush;

        expect(await repository.launchTap(), statusTap);
      },
    );

    test('launchTap: none when the app was not started by a push', () async {
      expect(await repository.launchTap(), isNull);
    });
  });

  group('notification area and channel', () {
    test('clearDelivered clears; a failure is logged, not thrown', () async {
      await repository.clearDelivered();
      expect(source.cancelAllDeliveredCalls, 1);

      source.cancelAllDeliveredError = Exception('plugin');
      await repository.clearDelivered();
      expect(logged, contains(contains('Clearing the notification area')));
    });

    test('ensureChannel creates the "notifications" channel under the '
        'name', () async {
      await repository.ensureChannel('Notifications');
      await repository.ensureChannel('الإشعارات');

      expect(source.channelsCreated, [
        (id: 'notifications', name: 'Notifications'),
        (id: 'notifications', name: 'الإشعارات'),
      ]);
    });

    test('ensureChannel never throws', () async {
      source.createChannelError = Exception('plugin');

      await repository.ensureChannel('Notifications');

      expect(logged, contains(contains('Creating the push channel failed')));
    });
  });
}

/// [FakePushMessagingDataSource] with its own foreground stream, so a test
/// can put an error on it.
class _StreamSource extends FakePushMessagingDataSource {
  _StreamSource({required this.foreground});

  final Stream<Map<String, Object?>> foreground;

  @override
  Stream<Map<String, Object?>> get onForegroundMessage => foreground;
}

/// A push service whose iOS presentation call fails.
class _NoPresentationSource extends FakePushMessagingDataSource {
  @override
  Future<void> setForegroundPresentationNone() async =>
      throw StateError('plugin');
}
