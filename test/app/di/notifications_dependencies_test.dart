import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/notifications_dependencies.dart';
import 'package:apply_uni_app/app/push_highlight_channel.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_permission_status.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/unavailable_push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_store.dart';
import 'package:apply_uni_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:apply_uni_app/features/notifications/data/repositories/push_repository_impl.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/clear_delivered_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/ensure_notification_channel_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/get_notification_permission_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_pre_prompt_shown_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/prefetch_push_address_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/request_notification_permission_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/should_show_pre_prompt_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/turn_on_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_foreground_push_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_unread_count_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/pre_prompt_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/unread_badge_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_push_messaging_data_source.dart';

void main() {
  late GetIt locator;
  late Env env;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    locator = GetIt.asNewInstance();
    env = Env.fromMap(const {
      'FLAVOR': 'dev',
      'API_BASE_URL': 'https://api.example.com',
    }, expected: Flavor.dev);
    registerCoreDependencies(
      locator,
      env,
      await SharedPreferences.getInstance(),
    );
    registerNetworkDependencies(locator, env);
  });

  tearDown(() => locator.reset());

  group('registerNotificationsDependencies', () {
    test('resolves the data sources, the repository and the store with the '
        'unavailable push service', () {
      registerNotificationsDependencies(
        locator,
        pushDataSource: const UnavailablePushMessagingDataSource(),
      );

      expect(
        locator<PushMessagingDataSource>(),
        isA<UnavailablePushMessagingDataSource>(),
      );
      expect(
        locator<NotificationsRemoteDataSource>(),
        isA<NotificationsRemoteDataSource>(),
      );
      expect(
        locator<NotificationsRepository>(),
        isA<NotificationsRepositoryImpl>(),
      );
      expect(locator<NotificationsStore>(), isA<NotificationsStore>());
    });

    test('registers the push service it is given', () {
      final fake = FakePushMessagingDataSource();
      registerNotificationsDependencies(locator, pushDataSource: fake);

      expect(locator<PushMessagingDataSource>(), same(fake));
    });

    test('the store and the repository are one instance for the app', () {
      registerNotificationsDependencies(
        locator,
        pushDataSource: FakePushMessagingDataSource(),
      );

      expect(
        locator<NotificationsStore>(),
        same(locator<NotificationsStore>()),
      );
      expect(
        locator<NotificationsRepository>(),
        same(locator<NotificationsRepository>()),
      );
    });

    test('the push repository is one object under three names, and its use '
        'cases are singletons', () {
      registerNotificationsDependencies(
        locator,
        pushDataSource: FakePushMessagingDataSource(),
      );

      final impl = locator<PushRepositoryImpl>();
      expect(locator<PushRepository>(), same(impl));
      expect(locator<PushAddressSource>(), same(impl));
      expect(
        locator<PrefetchPushAddressUseCase>(),
        same(locator<PrefetchPushAddressUseCase>()),
      );
      expect(
        locator<EnsureNotificationChannelUseCase>(),
        same(locator<EnsureNotificationChannelUseCase>()),
      );
    });

    test('registers its scope with the cleaner: sign-out clears the area and '
        'cancels the address, expiry does neither (T041)', () async {
      final fake = FakePushMessagingDataSource();
      registerNotificationsDependencies(locator, pushDataSource: fake);
      final cleaner = locator<UserDataCleaner>();

      await cleaner.sessionExpired();
      expect(fake.cancelAllDeliveredCalls, 0);
      expect(fake.deleteAddressCalls, 0);

      await cleaner.signedOut();
      await pumpEventQueue();
      expect(fake.cancelAllDeliveredCalls, 1);
      expect(fake.deleteAddressCalls, 1);
    });

    test('the feed is the store itself', () {
      registerNotificationsDependencies(
        locator,
        pushDataSource: FakePushMessagingDataSource(),
      );

      expect(
        locator<NotificationsFeed>(),
        same(locator<NotificationsStore>()),
      );
    });

    test('the use cases are singletons and the list cubit is a new one each '
        'time', () async {
      registerNotificationsDependencies(
        locator,
        pushDataSource: FakePushMessagingDataSource(),
      );

      expect(
        locator<LoadNotificationsUseCase>(),
        same(locator<LoadNotificationsUseCase>()),
      );
      expect(
        locator<WatchNotificationsUseCase>(),
        same(locator<WatchNotificationsUseCase>()),
      );
      expect(
        locator<MarkNotificationReadUseCase>(),
        same(locator<MarkNotificationReadUseCase>()),
      );
      final first = locator<NotificationsListCubit>();
      final second = locator<NotificationsListCubit>();
      addTearDown(first.close);
      addTearDown(second.close);
      expect(first, isNot(same(second)));
    });

    test('the highlight channel is one object for the app: the tap router '
        'sends on it and each list cubit listens (T047)', () {
      registerNotificationsDependencies(
        locator,
        pushDataSource: FakePushMessagingDataSource(),
      );

      expect(
        locator<PushHighlightChannel>(),
        same(locator<PushHighlightChannel>()),
      );
    });

    test('the push banner and tray use cases are singletons over the push '
        'repository (T044, T046)', () async {
      final fake = FakePushMessagingDataSource();
      registerNotificationsDependencies(locator, pushDataSource: fake);

      expect(
        locator<WatchForegroundPushUseCase>(),
        same(locator<WatchForegroundPushUseCase>()),
      );
      expect(
        locator<ClearDeliveredNotificationsUseCase>(),
        same(locator<ClearDeliveredNotificationsUseCase>()),
      );

      final messages = <PushMessage>[];
      final sub = locator<WatchForegroundPushUseCase>()(
        const NoParams(),
      ).listen(messages.add);
      addTearDown(sub.cancel);
      fake.emitForegroundMessage(const {
        'data': {'notificationId': '7'},
      });
      await pumpEventQueue();
      expect(messages, [const PushMessage(notificationId: 7)]);

      // The cubit's `open` calls it; here only the wiring is checked, since
      // opening would load the list from the network.
      expect(fake.cancelAllDeliveredCalls, 0);
      await locator<ClearDeliveredNotificationsUseCase>()(const NoParams());
      expect(fake.cancelAllDeliveredCalls, 1);
    });

    test('the unread count use case is a singleton and the badge cubit a new '
        'one each time, both reading the store', () async {
      registerNotificationsDependencies(
        locator,
        pushDataSource: FakePushMessagingDataSource(),
      );

      expect(
        locator<WatchUnreadCountUseCase>(),
        same(locator<WatchUnreadCountUseCase>()),
      );
      final first = locator<UnreadBadgeCubit>();
      final second = locator<UnreadBadgeCubit>();
      addTearDown(first.close);
      addTearDown(second.close);
      expect(first, isNot(same(second)));
      // Nothing loaded yet: no badge.
      expect(first.state.count, isNull);
    });
  });

  group('the permission and the pre-prompt (T049, T050)', () {
    test('the use cases are singletons and the pre-prompt cubit is a new one '
        'each time', () {
      registerNotificationsDependencies(
        locator,
        pushDataSource: FakePushMessagingDataSource(),
      );

      expect(
        locator<GetNotificationPermissionUseCase>(),
        same(locator<GetNotificationPermissionUseCase>()),
      );
      expect(
        locator<RequestNotificationPermissionUseCase>(),
        same(locator<RequestNotificationPermissionUseCase>()),
      );
      expect(
        locator<TurnOnNotificationsUseCase>(),
        same(locator<TurnOnNotificationsUseCase>()),
      );
      expect(
        locator<ShouldShowPrePromptUseCase>(),
        same(locator<ShouldShowPrePromptUseCase>()),
      );
      expect(
        locator<MarkPrePromptShownUseCase>(),
        same(locator<MarkPrePromptShownUseCase>()),
      );
      final first = locator<PrePromptCubit>();
      final second = locator<PrePromptCubit>();
      addTearDown(first.close);
      addTearDown(second.close);
      expect(first, isNot(same(second)));
    });

    test('the use cases reach the push service and the stored flags: due once '
        'for a signed-in student, then never; "turn on" asks the phone and '
        'records it', () async {
      final fake = FakePushMessagingDataSource()
        ..permission = PushPermissionStatus.notDetermined
        ..permissionAfterRequest = PushPermissionStatus.authorized;
      registerNotificationsDependencies(locator, pushDataSource: fake);
      const params = ShouldShowPrePromptParams(signedIn: true);
      final shouldShow = locator<ShouldShowPrePromptUseCase>();

      expect((await shouldShow(params)).toNullable(), isTrue);
      expect(
        (await shouldShow(
          const ShouldShowPrePromptParams(signedIn: false),
        )).toNullable(),
        isFalse,
      );
      await locator<MarkPrePromptShownUseCase>()(const NoParams());
      expect((await shouldShow(params)).toNullable(), isFalse);

      final answer = await locator<TurnOnNotificationsUseCase>()(
        const NoParams(),
      );
      expect(answer.toNullable(), NotificationPermission.granted);
      expect(fake.requestPermissionCalls, 1);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('notifications.askedBefore'), isTrue);
      expect(prefs.getBool('notifications.prePromptShown'), isTrue);
    });
  });

  group('configureDependencies', () {
    test('registers the notifications with the unavailable push service '
        'unless one is given', () async {
      addTearDown(sl.reset);
      await configureDependencies(env);

      expect(
        sl<PushMessagingDataSource>(),
        isA<UnavailablePushMessagingDataSource>(),
      );
      expect(sl<NotificationsStore>(), same(sl<NotificationsStore>()));
      final cubit = sl<NotificationsListCubit>();
      addTearDown(cubit.close);
      expect(sl<NotificationsFeed>(), same(sl<NotificationsStore>()));
    });

    test('auth finds the push repository as its address source', () async {
      addTearDown(sl.reset);
      await configureDependencies(env);

      expect(sl<PushAddressSource>(), same(sl<PushRepository>()));
    });

    test('takes the push service as an override', () async {
      addTearDown(sl.reset);
      final fake = FakePushMessagingDataSource();
      await configureDependencies(env, pushDataSource: fake);

      expect(sl<PushMessagingDataSource>(), same(fake));
    });
  });
}
