import 'dart:convert';

import 'package:apply_uni_app/app/app.dart';
import 'package:apply_uni_app/app/bootstrap.dart';
import 'package:apply_uni_app/app/di/auth_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/preferences_service_impl.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/mocks.dart';
import 'auth_api_harness.dart';
import 'auth_fixtures.dart';

/// Sign in end to end (US2, T038): the real router, guard, [AuthBloc],
/// cubit, use cases, repository and API stack. Only the server (a scripted
/// adapter serving captured fixtures) and the device storage are fake.
void main() {
  late AuthApiHarness api;

  setUp(() async {
    api = AuthApiHarness();
    final storage = api.secureStorage;
    when(() => storage.writeToken(any())).thenAnswer((_) async {});
    when(() => storage.writeUserId(any())).thenAnswer((_) async {});
    when(() => storage.writeSessionDetails(any())).thenAnswer((_) async {});
    when(storage.deleteExpiredStudentMarker).thenAnswer((_) async {});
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
      ..registerLazySingleton<AppLogger>(MockAppLogger.new);
    registerConnectivityDependencies(sl);
    registerAuthDependencies(sl);
  });

  tearDown(() async {
    Intl.defaultLocale = null;
    await sl.reset();
    await api.dispose();
  });

  /// Boots the app signed out on Sign in, as bootstrap builds it.
  Future<GoRouter> boot(WidgetTester tester) async {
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
    final authBloc = sl<AuthBloc>(param1: const AuthState.unauthenticated());
    addTearDown(authBloc.close);
    final router = createSessionRouter(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
      authBloc: authBloc,
      onboarding: OnboardingStatus(seen: true),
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
    await tester.pumpAndSettle();
    return router;
  }

  String location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.toString();

  /// Types the credentials and taps "Sign in".
  Future<void> signIn(WidgetTester tester) async {
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), '  Student@Example.com ');
    await tester.enterText(fields.at(1), ' secret-pass ');
    final button = find.widgetWithText(AppButton, 'Sign in');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('signs in, opens Explore and saves the session', (
    tester,
  ) async {
    api.adapter.onPath(
      ApiEndpoints.authLogin,
      authFakeResponse('login_success_200'),
    );
    final router = await boot(tester);
    expect(location(router), AppRoutes.signInPath);

    await signIn(tester);

    expect(location(router), AppRoutes.explorePath);
    expect(find.byType(SignInPage), findsNothing);

    // One request, with the email trimmed and lower-cased and the password
    // as typed.
    expect(api.adapter.requests, hasLength(1));
    final body =
        jsonDecode(utf8.decode(api.adapter.requestBodies.single))
            as Map<String, Object?>;
    expect(body['email'], 'student@example.com');
    expect(body['password'], ' secret-pass ');

    // The session from the response is in secure storage.
    final token = switch (authFixture('login_success_200')) {
      {'body': {'data': {'token': final String token}}} => token,
      _ => fail('login_success_200 has no token'),
    };
    verify(() => api.secureStorage.writeToken(token));
    verify(() => api.secureStorage.writeUserId(any()));

    // Sign in was replaced, not stacked: back has nowhere to go.
    expect(router.canPop(), isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(location(router), AppRoutes.explorePath);
    expect(find.byType(SignInPage), findsNothing);
  });

  testWidgets('a wrong password stays on Sign in with the message', (
    tester,
  ) async {
    api.adapter.onPath(
      ApiEndpoints.authLogin,
      authFakeResponse('login_wrong_password_400'),
    );
    final router = await boot(tester);

    await signIn(tester);

    expect(location(router), AppRoutes.signInPath);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('The email or password is incorrect.'), findsOneWidget);
    expect(api.adapter.requests, hasLength(1));
    verifyNever(() => api.secureStorage.writeToken(any()));
  });
}
