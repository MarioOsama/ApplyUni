import 'package:apply_uni_app/app/di/applications_dependencies.dart';
import 'package:apply_uni_app/app/di/apply_dependencies.dart';
import 'package:apply_uni_app/app/di/auth_dependencies.dart';
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/compare_dependencies.dart';
import 'package:apply_uni_app/app/di/contact_dependencies.dart';
import 'package:apply_uni_app/app/di/documents_dependencies.dart';
import 'package:apply_uni_app/app/di/notifications_dependencies.dart';
import 'package:apply_uni_app/app/di/profile_dependencies.dart';
import 'package:apply_uni_app/app/di/saved_dependencies.dart';
import 'package:apply_uni_app/app/di/settings_dependencies.dart';
import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service_impl.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/language_repository.dart';
import 'package:apply_uni_app/core/l10n/language_repository_impl.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/resolve_initial_language_usecase.dart';
import 'package:apply_uni_app/core/l10n/set_language_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/core/network/dio_api_client.dart';
import 'package:apply_uni_app/core/network/dio_factory.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/preferences_service_impl.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service_impl.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:apply_uni_app/core/utils/screen_privacy.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/unavailable_push_messaging_data_source.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's service locator.
///
/// Only bootstrap and route builders read from it; widgets get their
/// dependencies through constructors and blocs (CLAUDE.md §4).
final GetIt sl = GetIt.instance;

/// Registers every app dependency in [sl] for the given [env].
///
/// `SharedPreferences.getInstance()` is awaited here, once, so that every
/// registration can stay synchronous.
///
/// [pushDataSource] is the phone's push service (spec 008). Bootstrap passes
/// the Firebase-backed one once `Firebase.initializeApp` succeeded; left out,
/// the app has no push service, so tests that build the whole graph never
/// load a plugin.
Future<void> configureDependencies(
  Env env, {
  PushMessagingDataSource pushDataSource =
      const UnavailablePushMessagingDataSource(),
}) async {
  final prefs = await SharedPreferences.getInstance();
  registerCoreDependencies(sl, env, prefs);
  registerNetworkDependencies(sl, env);
  registerLocaleDependencies(sl);
  registerConnectivityDependencies(sl);
  // After the network: auth needs ApiClient and SessionExpiredNotifier.
  registerAuthDependencies(sl);
  // After the network: the catalogue needs ApiClient.
  registerCatalogueDependencies(sl);
  // Spec 007, after the catalogue (applications read its labels) and before
  // apply, whose Review reads the documents status. Documents come first: the
  // applications are empty for now and need nothing from it.
  registerDocumentsDependencies(sl);
  registerApplicationsDependencies(sl);
  // Spec 006, after the catalogue and auth: they read the catalogue and
  // register their per-student data with the UserDataCleaner.
  registerApplyDependencies(sl);
  registerSavedDependencies(sl);
  registerCompareDependencies(sl);
  // Spec 008, last: it needs the network and auth, and no one reads it yet.
  registerNotificationsDependencies(sl, pushDataSource: pushDataSource);
  // Spec 009, after Notifications: profile, settings and contact build on
  // auth. Empty for now; the stories fill them in.
  registerProfileDependencies(sl);
  registerSettingsDependencies(sl);
  registerContactDependencies(sl);
}

/// Registers the `core/` services in [sl].
///
/// Takes the locator as a parameter, like each feature's
/// `registerXDependencies(GetIt sl)`, so tests can pass a fresh
/// `GetIt.asNewInstance()`. Everything is a lazy singleton: these services
/// are app-wide, and none is built until first use.
void registerCoreDependencies(
  GetIt sl,
  Env env,
  SharedPreferences prefs,
) {
  // Public numbers and store ids that Settings (Rate, country list) and
  // Contact us both read (spec 009), unless a test registered another set.
  if (!sl.isRegistered<AppContacts>()) {
    sl.registerLazySingleton<AppContacts>(() => AppContacts.standard);
  }
  sl
    ..registerLazySingleton<Env>(() => env)
    ..registerLazySingleton<Redactor>(() => const Redactor())
    ..registerLazySingleton<AppLogger>(() => AppLogger(redactor: sl()))
    ..registerLazySingleton<SecureStorageService>(SecureStorageServiceImpl.new)
    ..registerLazySingleton<PreferencesService>(
      () => PreferencesServiceImpl(prefs),
    )
    // Features register their per-student data with it; auth runs it on
    // sign-out and expiry (spec 006, research R5).
    ..registerLazySingleton<UserDataCleaner>(
      () => UserDataCleaner(logger: sl()),
    )
    ..registerLazySingleton<ConnectivityService>(ConnectivityServiceImpl.new)
    // Apply's repository notifies it after a send; the applications list
    // listens (spec 007), so neither feature imports the other.
    ..registerLazySingleton<ApplicationsChangedNotifier>(
      ApplicationsChangedNotifier.new,
    )
    // Spec 007: D.7's "Open Settings" (iOS only).
    ..registerLazySingleton<AppSettingsOpener>(
      () => AppSettingsOpener(logger: sl()),
    )
    // The document preview turns it on; nothing else uses it (spec 007).
    ..registerLazySingleton<ScreenPrivacy>(
      () => MethodChannelScreenPrivacy(logger: sl()),
    )
    // Sentry is initialised only when crash reporting is enabled (see
    // bootstrap), so every other build drops reports instead.
    ..registerLazySingleton<ErrorReporter>(
      () => env.crashReportingEnabled
          ? SentryErrorReporter(redactor: sl())
          : const NoopErrorReporter(),
    );
}

/// Registers the app-language stack (`core/l10n`) in [sl].
///
/// Needs `PreferencesService` and `AppLogger` from
/// [registerCoreDependencies]. The repository and use cases are lazy
/// singletons; `LocaleCubit` is a factory, like every bloc, so whoever
/// provides it owns (and closes) its instance.
void registerLocaleDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<LanguageRepository>(
      () => LanguageRepositoryImpl(sl()),
    )
    ..registerLazySingleton<ResolveInitialLanguageUseCase>(
      () => ResolveInitialLanguageUseCase(sl()),
    )
    ..registerLazySingleton<SetLanguageUseCase>(
      () => SetLanguageUseCase(sl()),
    )
    ..registerFactory<LocaleCubit>(
      () => LocaleCubit(
        resolveInitialLanguage: sl(),
        setLanguage: sl(),
        logger: sl(),
      ),
    );
}

/// Registers the connectivity stack (`core/connectivity`) in [sl]: the
/// offline banner's, and the status forms read before they submit.
///
/// Needs `ConnectivityService` from [registerCoreDependencies]. The use
/// cases are lazy singletons: they share nothing between calls, so one
/// instance serves every page. `ConnectivityCubit` is a factory, because
/// each page that shows the banner provides (and closes) its own.
void registerConnectivityDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<WatchConnectivityUseCase>(
      () => WatchConnectivityUseCase(sl()),
    )
    ..registerLazySingleton<GetConnectivityStatusUseCase>(
      () => GetConnectivityStatusUseCase(sl()),
    )
    ..registerFactory<ConnectivityCubit>(
      () => ConnectivityCubit(watchConnectivity: sl()),
    );
}

/// Registers the API layer (`core/network`) in [sl].
///
/// Needs the services from [registerCoreDependencies]. All lazy
/// singletons: the app keeps one [Dio], and one [SessionExpiredNotifier] so
/// the session-expired latch is shared by every request.
void registerNetworkDependencies(GetIt sl, Env env) {
  sl
    ..registerLazySingleton<ApiResponseParser>(() => const ApiResponseParser())
    ..registerLazySingleton<SessionExpiredNotifier>(SessionExpiredNotifier.new)
    ..registerLazySingleton<Dio>(
      () => createApiDio(
        env: env,
        connectivity: sl(),
        secureStorage: sl(),
        sessionExpired: sl(),
        parser: sl(),
        logger: sl(),
        redactor: sl(),
      ),
    )
    ..registerLazySingleton<ApiClient>(
      () => DioApiClient(sl(), sl(), reporter: sl(), redactor: sl()),
    );
}
