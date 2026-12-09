import 'package:apply_uni_app/app/di/auth_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/auth/firebase_social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/auth/data/repositories/known_sign_in_methods_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/known_sign_in_methods_repository.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_social_auth_service.dart';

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

  group('registerAuthDependencies', () {
    test('registers the Firebase-backed social sign-in as one lazy '
        'singleton', () {
      registerAuthDependencies(locator);

      // Building it loads no plugin: both are touched only when a sign-in
      // runs, so the test needs no Firebase.
      final service = locator<SocialAuthService>();
      expect(service, isA<FirebaseSocialAuthService>());
      expect(locator<SocialAuthService>(), same(service));
    });

    test('keeps a social sign-in a test registered before', () {
      final fake = FakeSocialAuthService();
      locator.registerSingleton<SocialAuthService>(fake);

      registerAuthDependencies(locator);

      expect(locator<SocialAuthService>(), same(fake));
    });

    test('registers the known sign-in methods record as one lazy singleton, '
        'because it keeps its writes in order', () {
      registerAuthDependencies(locator);

      final record = locator<KnownSignInMethodsRepository>();
      expect(record, isA<KnownSignInMethodsRepositoryImpl>());
      expect(locator<KnownSignInMethodsRepository>(), same(record));
      expect(locator<GetSignInMethodsUseCase>(), isNotNull);
    });
  });

  group('the pending social sign-in', () {
    test('is one lazy singleton, cleared by the UserDataCleaner on '
        'sign-out', () async {
      registerAuthDependencies(locator);
      final session = locator<SocialSignInSession>();
      expect(locator<SocialSignInSession>(), same(session));

      session.set(
        const PendingSocialSignIn(
          provider: SocialProvider.google,
          idToken: 'token',
          outcome: PendingNeedsAccount(),
        ),
      );
      await locator<UserDataCleaner>().signedOut();

      expect(session.peek(), isNull);
    });
  });

  group('configureDependencies', () {
    test('the whole graph resolves the social sign-in', () async {
      addTearDown(sl.reset);
      await configureDependencies(env);

      expect(sl<SocialAuthService>(), isA<FirebaseSocialAuthService>());
    });
  });
}
