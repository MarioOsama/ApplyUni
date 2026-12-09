import 'package:apply_uni_app/app/di/applications_dependencies.dart';
import 'package:apply_uni_app/app/di/apply_dependencies.dart';
import 'package:apply_uni_app/app/di/auth_dependencies.dart';
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/compare_dependencies.dart';
import 'package:apply_uni_app/app/di/contact_dependencies.dart';
import 'package:apply_uni_app/app/di/documents_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/profile_dependencies.dart';
import 'package:apply_uni_app/app/di/saved_dependencies.dart';
import 'package:apply_uni_app/app/di/settings_dependencies.dart';
import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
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
import 'package:apply_uni_app/core/network/interceptors/auth_interceptor.dart';
import 'package:apply_uni_app/core/network/interceptors/connectivity_interceptor.dart';
import 'package:apply_uni_app/core/network/interceptors/error_interceptor.dart';
import 'package:apply_uni_app/core/network/interceptors/logging_interceptor.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:apply_uni_app/core/utils/screen_privacy.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_preferences_repository_impl.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/check_returning_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/create_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/expire_session_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_change_password_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_signed_in_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/mark_onboarding_seen_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/request_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/verify_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/watch_session_expiry_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/search_programmes_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/unavailable_push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_ticker.dart';
import '../../helpers/mocks.dart';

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
    registerLocaleDependencies(locator);
    registerNetworkDependencies(locator, env);
    registerConnectivityDependencies(locator);
    registerAuthDependencies(locator);
  });

  tearDown(() => locator.reset());

  test('registers the given Env instance', () {
    expect(identical(locator<Env>(), env), isTrue);
  });

  test('resolves every core service', () {
    expect(locator<Redactor>(), isA<Redactor>());
    expect(locator<AppLogger>(), isA<AppLogger>());
    expect(locator<SecureStorageService>(), isA<SecureStorageService>());
    expect(locator<PreferencesService>(), isA<PreferencesService>());
    expect(locator<ConnectivityService>(), isA<ConnectivityService>());
    expect(locator<ErrorReporter>(), isA<NoopErrorReporter>());
  });

  test('ScreenPrivacy is one app-wide instance, over the channel', () {
    expect(locator<ScreenPrivacy>(), isA<MethodChannelScreenPrivacy>());
    expect(
      identical(locator<ScreenPrivacy>(), locator<ScreenPrivacy>()),
      isTrue,
    );
  });

  test('ApplicationsChangedNotifier is one app-wide instance', () {
    expect(
      identical(
        locator<ApplicationsChangedNotifier>(),
        locator<ApplicationsChangedNotifier>(),
      ),
      isTrue,
    );
  });

  group('ErrorReporter', () {
    const dsn = 'https://key@o0.ingest.sentry.io/0';

    Future<ErrorReporter> reporterFor(
      Flavor flavor, {
      String? sentryDsn,
    }) async {
      final other = GetIt.asNewInstance();
      addTearDown(other.reset);
      final values = {
        'FLAVOR': flavor.name,
        'API_BASE_URL': 'https://api.example.com',
        'SENTRY_DSN': sentryDsn,
      };
      registerCoreDependencies(
        other,
        Env.fromMap(values, expected: flavor),
        await SharedPreferences.getInstance(),
      );
      return other<ErrorReporter>();
    }

    test('prod with a DSN reports to Sentry', () async {
      final reporter = await reporterFor(Flavor.prod, sentryDsn: dsn);

      expect(reporter, isA<SentryErrorReporter>());
    });

    test('prod without a DSN drops every report', () async {
      final reporter = await reporterFor(Flavor.prod);

      expect(reporter, isA<NoopErrorReporter>());
    });

    test('dev drops every report, even with a DSN', () async {
      final reporter = await reporterFor(Flavor.dev, sentryDsn: dsn);

      expect(reporter, isA<NoopErrorReporter>());
    });
  });

  group('locale', () {
    test('resolves the repository and both use cases as singletons', () {
      expect(locator<LanguageRepository>(), isA<LanguageRepositoryImpl>());
      expect(
        locator<ResolveInitialLanguageUseCase>(),
        isA<ResolveInitialLanguageUseCase>(),
      );
      expect(locator<SetLanguageUseCase>(), isA<SetLanguageUseCase>());
      expect(
        identical(locator<LanguageRepository>(), locator<LanguageRepository>()),
        isTrue,
      );
      expect(
        identical(locator<SetLanguageUseCase>(), locator<SetLanguageUseCase>()),
        isTrue,
      );
    });

    test('LocaleCubit is a factory: each resolve is a new instance', () async {
      final first = locator<LocaleCubit>();
      final second = locator<LocaleCubit>();
      addTearDown(first.close);
      addTearDown(second.close);

      expect(identical(first, second), isFalse);
    });
  });

  group('connectivity', () {
    setUp(() async {
      // A real ConnectivityCubit starts watching in its constructor, and the
      // real service would call the connectivity_plus platform channel.
      final service = MockConnectivityService();
      when(
        service.currentStatus,
      ).thenAnswer((_) async => ConnectivityStatus.online);
      when(
        () => service.onStatusChanged,
      ).thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
      await locator.unregister<ConnectivityService>();
      locator.registerLazySingleton<ConnectivityService>(() => service);
    });

    test('WatchConnectivityUseCase is a singleton', () {
      expect(
        identical(
          locator<WatchConnectivityUseCase>(),
          locator<WatchConnectivityUseCase>(),
        ),
        isTrue,
      );
    });

    test('GetConnectivityStatusUseCase is a singleton', () {
      expect(
        identical(
          locator<GetConnectivityStatusUseCase>(),
          locator<GetConnectivityStatusUseCase>(),
        ),
        isTrue,
      );
    });

    test('ConnectivityCubit is a factory: each resolve is a new '
        'instance', () {
      final first = locator<ConnectivityCubit>();
      final second = locator<ConnectivityCubit>();
      addTearDown(first.close);
      addTearDown(second.close);

      expect(identical(first, second), isFalse);
    });
  });

  group('network', () {
    // dio always keeps its own ImplyContentTypeInterceptor first (it isn't
    // exported, so it can't be named here); everything after it is ours.
    List<Type> ownInterceptors(Dio dio) {
      final all = [for (final i in dio.interceptors) i.runtimeType];
      expect(all.first.toString(), 'ImplyContentTypeInterceptor');
      return all.sublist(1);
    }

    test('ApiClient resolves to a DioApiClient singleton', () {
      expect(locator<ApiClient>(), isA<DioApiClient>());
      expect(identical(locator<ApiClient>(), locator<ApiClient>()), isTrue);
      expect(locator<ApiResponseParser>(), isA<ApiResponseParser>());
    });

    test('SessionExpiredNotifier is a singleton', () {
      expect(
        identical(
          locator<SessionExpiredNotifier>(),
          locator<SessionExpiredNotifier>(),
        ),
        isTrue,
      );
    });

    test('the Dio uses the API base options', () {
      final options = locator<Dio>().options;
      expect(options.baseUrl, 'https://api.example.com');
      expect(options.connectTimeout, const Duration(seconds: 15));
      expect(options.receiveTimeout, const Duration(seconds: 30));
      expect(options.sendTimeout, const Duration(seconds: 30));
      expect(options.responseType, ResponseType.plain);
    });

    test('with logging off, the Dio has three interceptors in order', () {
      expect(ownInterceptors(locator<Dio>()), [
        ConnectivityInterceptor,
        AuthInterceptor,
        ErrorInterceptor,
      ]);
    });

    test('with logging on, the LoggingInterceptor sits before the error '
        'one', () async {
      final logging = GetIt.asNewInstance();
      addTearDown(logging.reset);
      final loggingEnv = Env.fromMap(const {
        'FLAVOR': 'dev',
        'API_BASE_URL': 'https://api.example.com',
        'ENABLE_LOGGING': true,
      }, expected: Flavor.dev);
      registerCoreDependencies(
        logging,
        loggingEnv,
        await SharedPreferences.getInstance(),
      );
      registerNetworkDependencies(logging, loggingEnv);

      // flutter test runs in debug mode, so only the env flag decides.
      expect(ownInterceptors(logging<Dio>()), [
        ConnectivityInterceptor,
        AuthInterceptor,
        LoggingInterceptor,
        ErrorInterceptor,
      ]);
    });
  });

  group('auth', () {
    test('data sources and repositories are singletons', () {
      expect(locator<AuthRemoteDataSource>(), isA<AuthRemoteDataSource>());
      expect(locator<AuthLocalDataSource>(), isA<AuthLocalDataSource>());
      expect(locator<AuthRepository>(), isA<AuthRepositoryImpl>());
      expect(
        locator<AuthPreferencesRepository>(),
        isA<AuthPreferencesRepositoryImpl>(),
      );
      expect(
        identical(locator<AuthRepository>(), locator<AuthRepository>()),
        isTrue,
      );
    });

    test('every use case resolves, as a singleton', () {
      // Resolved only: some repository methods arrive with later stories.
      final resolvers = <Object Function()>[
        () => locator<SignInUseCase>(),
        () => locator<CreateAccountUseCase>(),
        () => locator<SignOutUseCase>(),
        () => locator<RestoreSessionUseCase>(),
        () => locator<WatchSessionExpiryUseCase>(),
        () => locator<ExpireSessionUseCase>(),
        () => locator<CheckReturningStudentUseCase>(),
        () => locator<ContinueAsGuestUseCase>(),
        () => locator<MarkOnboardingSeenUseCase>(),
        () => locator<GetSignInAttemptsUseCase>(),
        () => locator<GetSignedInStudentUseCase>(),
        () => locator<RequestResetCodeUseCase>(),
        () => locator<VerifyResetCodeUseCase>(),
        () => locator<ResetPasswordUseCase>(),
        () => locator<ChangePasswordUseCase>(),
        () => locator<GetChangePasswordAttemptsUseCase>(),
      ];
      for (final resolve in resolvers) {
        expect(identical(resolve(), resolve()), isTrue);
      }
    });

    test('the ticker is a PeriodicTicker singleton (spec 004)', () {
      expect(locator<Ticker>(), isA<PeriodicTicker>());
      expect(identical(locator<Ticker>(), locator<Ticker>()), isTrue);
    });

    test('an existing ticker is kept, so tests can use a fake', () {
      final other = GetIt.asNewInstance();
      addTearDown(other.reset);
      final ticker = FakeTicker();
      other.registerSingleton<Ticker>(ticker);

      registerAuthDependencies(other);

      expect(identical(other<Ticker>(), ticker), isTrue);
    });

    test('the clock is DateTime.now', () {
      final now = locator<DateTime Function()>();
      final before = DateTime.now();
      final read = now();
      expect(read.isBefore(before), isFalse);
      expect(read.difference(before), lessThan(const Duration(seconds: 1)));
    });

    test('an existing clock is kept', () {
      final other = GetIt.asNewInstance();
      addTearDown(other.reset);
      DateTime fixed() => DateTime.utc(2026);
      other.registerLazySingleton<DateTime Function()>(() => fixed);

      registerAuthDependencies(other);

      expect(other<DateTime Function()>()(), DateTime.utc(2026));
    });

    test('AuthBloc is a factory that starts in the given state', () async {
      final first = locator<AuthBloc>(param1: const AuthState.guest());
      final second = locator<AuthBloc>(
        param1: const AuthState.unauthenticated(),
      );
      addTearDown(first.close);
      addTearDown(second.close);

      expect(identical(first, second), isFalse);
      expect(first.state, const AuthState.guest());
      expect(second.state, const AuthState.unauthenticated());
    });

    test('SignInCubit is a factory: each page gets its own', () async {
      final first = locator<SignInCubit>();
      final second = locator<SignInCubit>();
      addTearDown(first.close);
      addTearDown(second.close);

      expect(identical(first, second), isFalse);
      expect(first.state, const SignInState());
    });

    test(
      'PasswordRecoveryBloc is a factory that starts in the given mode, '
      'with the given email',
      () async {
        final first = locator<PasswordRecoveryBloc>(
          param1: RecoveryMode.public,
          param2: 'student@example.com',
        );
        final second = locator<PasswordRecoveryBloc>(
          param1: RecoveryMode.ownAccount,
        );
        addTearDown(first.close);
        addTearDown(second.close);

        expect(identical(first, second), isFalse);
        expect(
          first.state,
          const PasswordRecoveryState(
            email: EmailInput.dirty('student@example.com'),
          ),
        );
        expect(
          second.state,
          const PasswordRecoveryState(mode: RecoveryMode.ownAccount),
        );
      },
    );
  });

  group('spec 006 features', () {
    test('apply, saved and compare register after the catalogue, and '
        'everything still resolves', () {
      registerCatalogueDependencies(locator);
      registerApplyDependencies(locator);
      registerSavedDependencies(locator);
      registerCompareDependencies(locator);

      expect(locator<CatalogueRepository>(), isNotNull);
      expect(locator<SearchProgrammesUseCase>(), isNotNull);
      expect(locator<AuthRepository>(), isA<AuthRepositoryImpl>());
      expect(locator<UserDataCleaner>(), isNotNull);
    });
  });

  group('spec 007 features', () {
    test('documents and applications register after the network and the '
        'catalogue, before apply, and everything still resolves', () {
      registerCatalogueDependencies(locator);
      registerDocumentsDependencies(locator);
      registerApplicationsDependencies(locator);
      registerApplyDependencies(locator);
      registerSavedDependencies(locator);
      registerCompareDependencies(locator);

      expect(locator<DocumentsRepository>(), isNotNull);
      expect(locator<GetDocumentsStatusUseCase>(), isNotNull);
      expect(locator<CatalogueRepository>(), isNotNull);
    });

    test('configureDependencies composes them with the rest', () async {
      addTearDown(sl.reset);
      await configureDependencies(env);

      expect(sl<DocumentsRepository>(), isNotNull);
      expect(sl<GetDocumentsStatusUseCase>(), isNotNull);
    });
  });

  group('spec 008 features', () {
    test('configureDependencies composes the notifications, with no push '
        'service unless one is given', () async {
      addTearDown(sl.reset);
      await configureDependencies(env);

      expect(sl<NotificationsRepository>(), isNotNull);
      expect(
        sl<PushMessagingDataSource>(),
        isA<UnavailablePushMessagingDataSource>(),
      );
    });
  });

  group('spec 009 features', () {
    test('AppContacts is the standard set, as one app-wide instance', () {
      expect(locator<AppContacts>(), AppContacts.standard);
      expect(
        identical(locator<AppContacts>(), locator<AppContacts>()),
        isTrue,
      );
    });

    test('a set registered before the core services is kept', () async {
      const own = AppContacts(appStoreId: '123');
      final other = GetIt.asNewInstance()
        ..registerLazySingleton<AppContacts>(() => own);
      addTearDown(other.reset);

      registerCoreDependencies(
        other,
        env,
        await SharedPreferences.getInstance(),
      );

      expect(identical(other<AppContacts>(), own), isTrue);
    });

    test('the profile, settings and contact registrations run on their '
        'own, and add nothing yet', () {
      final before = locator<AppContacts>();

      registerProfileDependencies(locator);
      registerSettingsDependencies(locator);
      registerContactDependencies(locator);

      expect(identical(locator<AppContacts>(), before), isTrue);
    });

    test('configureDependencies calls them and resolves AppContacts', () async {
      addTearDown(sl.reset);
      await configureDependencies(env);

      expect(sl<AppContacts>(), AppContacts.standard);
    });
  });
}
