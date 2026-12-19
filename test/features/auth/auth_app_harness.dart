import 'package:apply_uni_app/app/app.dart';
import 'package:apply_uni_app/app/bootstrap.dart';
import 'package:apply_uni_app/app/di/auth_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/profile_dependencies.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/preferences_service_impl.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/mark_onboarding_seen_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_explore.dart';
import '../../helpers/fake_settings.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_documents.dart';
import '../../helpers/no_saved.dart';
import 'auth_api_harness.dart';

/// The app's auth stack for end-to-end tests: the real router, guard,
/// [AuthBloc], cubits, use cases, repository and API stack, over [api]'s
/// scripted server and fake device storage.
///
/// Call [registerAuthApp] from `setUp`; it removes everything again when
/// the test ends. The app logs to [logger] when given, else to a mock.
///
/// With a [pushAddressSource] (spec 008) the sign-in asks it for the push
/// address, as it does where the notifications feature is registered.
Future<void> registerAuthApp(
  AuthApiHarness api, {
  AppLogger? logger,
  PushAddressSource? pushAddressSource,
}) async {
  final storage = api.secureStorage;
  when(() => storage.writeToken(any())).thenAnswer((_) async {});
  when(() => storage.writeUserId(any())).thenAnswer((_) async {});
  when(() => storage.writeSessionDetails(any())).thenAnswer((_) async {});
  when(storage.deleteExpiredStudentMarker).thenAnswer((_) async {});
  // No session expired before: every sign-in may return (FR-028).
  when(storage.readExpiredStudentMarker).thenAnswer((_) async => null);
  when(
    () => api.connectivity.onStatusChanged,
  ).thenAnswer((_) => const Stream<ConnectivityStatus>.empty());

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  sl
    ..registerLazySingleton<ApiClient>(() => api.client)
    ..registerLazySingleton<SecureStorageService>(() => storage)
    ..registerLazySingleton<PreferencesService>(
      () => PreferencesServiceImpl(prefs),
    )
    ..registerLazySingleton<ConnectivityService>(() => api.connectivity)
    ..registerLazySingleton<SessionExpiredNotifier>(() => api.sessionExpired)
    ..registerLazySingleton<AppLogger>(() => logger ?? MockAppLogger())
    ..registerLazySingleton<UserDataCleaner>(
      () => UserDataCleaner(logger: sl()),
    );
  if (pushAddressSource != null) {
    sl.registerLazySingleton<PushAddressSource>(() => pushAddressSource);
  }
  registerConnectivityDependencies(sl);
  registerAuthDependencies(sl);
  // The signed-in Profile tab reads it (spec 009 US5).
  registerProfileDependencies(sl);
  // Explore is tested on its own; the flows only need it on screen.
  registerFakeExplore();
  // The Profile tab's settings rows (spec 009 US10).
  registerFakeSettings(sl);
  registerNoSaved();
  registerNoDocuments();

  addTearDown(() async {
    Intl.defaultLocale = null;
    await sl.reset();
    await api.dispose();
  });
}

/// Boots the app as bootstrap builds it, at the design size: signed out, on
/// Sign in, unless [initial] says otherwise (a signed-in launch opens
/// Explore). Unless [onboardingSeen], a signed-out launch opens Welcome;
/// reaching Sign in or Create account stores the flag, as in the app.
///
/// Without [settle] only the first frame is pumped, for checks of what the
/// launch shows before anything moves.
Future<GoRouter> bootAuthApp(
  WidgetTester tester, {
  AuthState initial = const AuthState.unauthenticated(),
  bool onboardingSeen = true,
  bool settle = true,
}) async {
  tester.view
    ..physicalSize = const Size(402, 874)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final localeCubit = MockLocaleCubit();
  whenListen(
    localeCubit,
    const Stream<LocaleState>.empty(),
    initialState: const LocaleState(),
  );
  final authBloc = sl<AuthBloc>(param1: initial);
  addTearDown(authBloc.close);
  final router = createSessionRouter(
    flavor: Flavor.prod,
    errorReporter: const NoopErrorReporter(),
    authBloc: authBloc,
    onboarding: OnboardingStatus(
      seen: onboardingSeen,
      save: () => sl<MarkOnboardingSeenUseCase>()(const NoParams()),
    ),
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    App(
      env: Env.fromMap(
        const {'FLAVOR': 'prod', 'API_BASE_URL': 'https://api.example.com'},
        expected: Flavor.prod,
      ),
      router: router,
      localeCubit: localeCubit,
      authBloc: authBloc,
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return router;
}

/// The router's current location, query included.
String routerLocation(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();
