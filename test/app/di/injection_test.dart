import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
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
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
}
