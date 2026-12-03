import 'package:apply_uni_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_store.dart';
import 'package:apply_uni_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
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
/// The store is one instance for the app: the badge, the list and the push
/// handling all read the same snapshot (research R9). The domain reaches it
/// through `NotificationsFeed`, which resolves to that same instance.
// Later tasks add the other use cases, the push repository (T036) and the
// other cubits to this function.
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
    ..registerLazySingleton<NotificationsStore>(
      () => NotificationsStore(repository: sl()),
    )
    ..registerLazySingleton<NotificationsFeed>(() => sl<NotificationsStore>())
    ..registerLazySingleton(() => LoadNotificationsUseCase(sl()))
    ..registerLazySingleton(() => WatchNotificationsUseCase(sl()))
    ..registerLazySingleton(
      () => MarkNotificationReadUseCase(feed: sl(), repository: sl()),
    )
    ..registerFactory(
      () => NotificationsListCubit(
        loadNotifications: sl(),
        watchNotifications: sl(),
        markNotificationRead: sl(),
      ),
    );
}
