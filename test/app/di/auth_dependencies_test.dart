import 'package:apply_uni_app/app/di/auth_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/auth/firebase_social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/features/auth/data/repositories/known_sign_in_methods_repository_impl.dart';
import 'package:apply_uni_app/features/auth/data/repositories/social_auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/known_sign_in_methods_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/pending_social_sign_in_store.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/complete_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_pending_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_social_link_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_social_auth_service.dart';
import '../../helpers/mocks.dart';

void main() {
  setUpAll(() => registerFallbackValue(const NoParams()));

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

  group('the Google and Apple sign-in (spec 009 US1)', () {
    test('the repository and the use case are lazy singletons', () {
      registerAuthDependencies(locator);

      final repository = locator<SocialAuthRepository>();
      expect(repository, isA<SocialAuthRepositoryImpl>());
      expect(locator<SocialAuthRepository>(), same(repository));
      final useCase = locator<SocialSignInUseCase>();
      expect(locator<SocialSignInUseCase>(), same(useCase));
    });

    test('the cubit is a new instance each time', () async {
      registerAuthDependencies(locator);
      locator.registerLazySingleton<GetConnectivityStatusUseCase>(
        MockGetConnectivityStatusUseCase.new,
      );

      final first = locator<SocialSignInCubit>();
      final second = locator<SocialSignInCubit>();
      addTearDown(first.close);
      addTearDown(second.close);

      expect(first, isNot(same(second)));
      expect(first.state, const SocialSignInState.idle());
    });

    test('the domain store is the session holder the routes read', () {
      registerAuthDependencies(locator);

      expect(
        locator<PendingSocialSignInStore>(),
        same(locator<SocialSignInSession>()),
      );
    });

    test('the use case offers what the registered service offers', () {
      final fake = FakeSocialAuthService(
        available: const [SocialProvider.google],
      );
      locator.registerSingleton<SocialAuthService>(fake);
      registerAuthDependencies(locator);
      locator.registerLazySingleton<GetConnectivityStatusUseCase>(
        MockGetConnectivityStatusUseCase.new,
      );

      expect(locator<SocialSignInCubit>().available, const [
        SocialProvider.google,
      ]);
    });

    test('the auth repository gets the provider service, so sign-out signs '
        'out of the provider', () async {
      final fake = FakeSocialAuthService();
      locator.registerSingleton<SocialAuthService>(fake);
      registerAuthDependencies(locator);

      // The secure storage plugin isn't there in a unit test; an empty store
      // is enough: the device is cleared and the provider is signed out.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
            (_) async => null,
          );
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel(
                'plugins.it_nomads.com/flutter_secure_storage',
              ),
              null,
            ),
      );
      await locator<AuthRepository>().signOut();

      expect(fake.signOutCalls, 1);
    });
  });

  group('Complete your account (spec 009 US2)', () {
    test('the use cases are lazy singletons', () {
      registerAuthDependencies(locator);

      final complete = locator<CompleteSocialAccountUseCase>();
      expect(locator<CompleteSocialAccountUseCase>(), same(complete));
      expect(locator<GetPendingSocialSignInUseCase>(), isNotNull);
      expect(locator<DiscardSocialSignInUseCase>(), isNotNull);
      expect(locator<StartSocialLinkUseCase>(), isNotNull);
    });

    test('the cubit is a new instance each time, over the same pending '
        'sign-in', () async {
      locator.registerSingleton<SocialAuthService>(FakeSocialAuthService());
      registerAuthDependencies(locator);
      locator.registerLazySingleton<GetConnectivityStatusUseCase>(
        MockGetConnectivityStatusUseCase.new,
      );
      // The auth DI already registers the real one; the test swaps it.
      final countries = MockLoadCountriesUseCase();
      when(
        () => countries(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
      locator
        ..unregister<LoadCountriesUseCase>()
        ..registerSingleton<LoadCountriesUseCase>(countries);
      locator<SocialSignInSession>().set(
        const PendingSocialSignIn(
          provider: SocialProvider.apple,
          idToken: 'token',
          outcome: PendingNeedsAccount(),
        ),
      );

      final first = locator<CompleteAccountCubit>();
      final second = locator<CompleteAccountCubit>();
      addTearDown(first.close);
      addTearDown(second.close);

      expect(first, isNot(same(second)));
      expect(first.state.provider, SocialProvider.google);
      await first.init();
      expect(first.state.provider, SocialProvider.apple);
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
