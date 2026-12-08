import 'package:apply_uni_app/app/push_highlight_channel.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_store.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_user_data_scope.dart';
import 'package:apply_uni_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:apply_uni_app/features/notifications/data/repositories/push_repository_impl.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/cancel_pending_push_address_usecase.dart';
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
import 'package:get_it/get_it.dart';

/// Registers the notifications feature (spec 008): the list from the
/// `Notifications` endpoints and the phone's push service.
///
/// Runs after the network (the data source needs `ApiClient`) and auth
/// (CLAUDE.md §4: the app layer composes the features).
///
/// [pushDataSource] is passed in, not built here, because the real one needs
/// `Firebase.initializeApp` to have succeeded, which only bootstrap knows
/// (research R6): bootstrap passes the Firebase-backed one, or the
/// unavailable one when it failed; tests pass the unavailable one or the
/// fake, so no test loads a plugin.
///
/// The push repository is one object under three names: the concrete
/// `PushRepositoryImpl`, the domain's `PushRepository`, and auth's
/// `PushAddressSource` (auth's sign-in resolves that one if it is registered;
/// auth imports nothing from here).
///
/// The store is one instance for the app: the badge, the list and the push
/// handling all read the same snapshot (research R9). The domain reaches it
/// through `NotificationsFeed`, which resolves to that same instance.
// Later tasks add the other use cases and cubits to this function.
void registerNotificationsDependencies(
  GetIt sl, {
  required PushMessagingDataSource pushDataSource,
}) {
  sl
    ..registerLazySingleton<PushMessagingDataSource>(() => pushDataSource)
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => NotificationsRemoteDataSource(sl()),
    )
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(remote: sl(), logger: sl()),
    )
    ..registerLazySingleton<PushRepositoryImpl>(
      () => PushRepositoryImpl(
        source: sl(),
        preferences: sl(),
        logger: sl(),
        settings: sl(),
      ),
    )
    ..registerLazySingleton<PushRepository>(() => sl<PushRepositoryImpl>())
    ..registerLazySingleton<PushAddressSource>(() => sl<PushRepositoryImpl>())
    ..registerLazySingleton<NotificationsStore>(
      () => NotificationsStore(repository: sl()),
    )
    ..registerLazySingleton<NotificationsFeed>(() => sl<NotificationsStore>())
    ..registerLazySingleton(() => LoadNotificationsUseCase(sl()))
    ..registerLazySingleton(() => WatchNotificationsUseCase(sl()))
    ..registerLazySingleton(() => WatchUnreadCountUseCase(sl()))
    ..registerLazySingleton(() => PrefetchPushAddressUseCase(sl()))
    ..registerLazySingleton(() => CancelPendingPushAddressUseCase(sl()))
    ..registerLazySingleton(() => EnsureNotificationChannelUseCase(sl()))
    ..registerLazySingleton(() => WatchForegroundPushUseCase(sl()))
    ..registerLazySingleton(() => ClearDeliveredNotificationsUseCase(sl()))
    ..registerLazySingleton(() => GetNotificationPermissionUseCase(sl()))
    ..registerLazySingleton(() => RequestNotificationPermissionUseCase(sl()))
    ..registerLazySingleton(() => TurnOnNotificationsUseCase(sl()))
    ..registerLazySingleton(() => ShouldShowPrePromptUseCase(sl()))
    ..registerLazySingleton(() => MarkPrePromptShownUseCase(sl()))
    ..registerLazySingleton(
      () => MarkNotificationReadUseCase(feed: sl(), repository: sl()),
    )
    // A tap on a push while the list is open reaches the list's cubit here
    // (R12); the tap router sends, each cubit listens while it lives.
    ..registerLazySingleton(PushHighlightChannel.new)
    ..registerFactory(() => UnreadBadgeCubit(sl()))
    ..registerFactory(
      () => PrePromptCubit(
        shouldShow: sl(),
        markShown: sl(),
        turnOn: sl(),
      ),
    )
    ..registerFactory(
      () => NotificationsListCubit(
        loadNotifications: sl(),
        watchNotifications: sl(),
        markNotificationRead: sl(),
        clearDeliveredNotifications: sl(),
        getPermission: sl(),
        turnOnNotifications: sl(),
        highlightRequests: sl<PushHighlightChannel>().requests,
      ),
    );
  // Sign-out clears the list, the tray and the address; expiry only the list
  // (T041). Auth runs the cleaner and knows nothing of this feature.
  sl<UserDataCleaner>().register(
    NotificationsUserDataScope(feed: sl(), push: sl(), address: sl()),
  );
}
