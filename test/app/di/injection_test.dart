import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/language_repository.dart';
import 'package:apply_uni_app/core/l10n/language_repository_impl.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/resolve_initial_language_usecase.dart';
import 'package:apply_uni_app/core/l10n/set_language_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
}
