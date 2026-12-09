import 'dart:convert';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service_impl.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fake_push_address_source.dart';
import 'auth_api_harness.dart';
import 'auth_app_harness.dart';
import 'auth_fixtures.dart';
import 'auth_samples.dart';

/// Sign out end to end (US6, T060): the real router, guard, `AuthBloc`,
/// repository, API stack and secure-storage service, over an in-memory
/// key store and a scripted server.
void main() {
  final en = AppLocalizationsEn();
  late AuthApiHarness api;
  late FakePushAddressSource pushSource;

  setUp(() async {
    api = AuthApiHarness();
    pushSource = FakePushAddressSource();
    await registerAuthApp(api, pushAddressSource: pushSource);
    // The real service, so "empty" means the keys are gone (FR-024).
    FlutterSecureStorage.setMockInitialValues({});
    await sl.unregister<SecureStorageService>();
    sl.registerLazySingleton<SecureStorageService>(
      () => SecureStorageServiceImpl(storage: const FlutterSecureStorage()),
    );
    // A signed-in student on a device that has been set up before.
    await sl<AuthLocalDataSource>().saveSession(sampleSession);
    final preferences = sl<PreferencesService>();
    await preferences.writeLanguageCode('ar');
    await preferences.markOnboardingSeen();
    await preferences.markFirstLaunchDone();
  });

  Future<GoRouter> openProfile(WidgetTester tester) async {
    final router = await bootAuthApp(
      tester,
      initial: AuthState.authenticated(student: sampleSession.student),
    );
    expect(routerLocation(router), AppRoutes.explorePath);
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(AppTab.profile.label(en)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePage), findsOneWidget);
    return router;
  }

  Future<void> tapSignOut(WidgetTester tester, String button) async {
    await tester.ensureVisible(find.text(isolate(en.profileSignOut)));
    await tester.tap(find.text(isolate(en.profileSignOut)));
    await tester.pumpAndSettle();
    expect(find.byType(AppConfirmSheet), findsOneWidget);
    // Over the whole screen, as A.12 draws it: the tab bar is under the
    // scrim, not beside the sheet.
    expect(
      Navigator.of(tester.element(find.byType(AppConfirmSheet))),
      same(AppRouter.rootNavigatorKey.currentState),
    );
    expect(
      tester.getRect(find.byType(AppConfirmSheet)).bottom,
      greaterThan(tester.getRect(find.byType(AppTabBar)).top),
    );
    await tester.tap(find.widgetWithText(AppButton, button));
    await tester.pumpAndSettle();
  }

  Future<void> expectSignedOutDevice() async {
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
    // Device-level preferences stay (FR-025).
    final preferences = sl<PreferencesService>();
    expect(await preferences.readLanguageCode(), 'ar');
    expect(await preferences.isOnboardingSeen(), isTrue);
    // A relaunch opens Sign in, not the shell (US6 #5).
    expect(
      await sl<RestoreSessionUseCase>()(const NoParams()),
      const Right<Failure, LaunchState>(
        SignedOutAtLaunch(onboardingSeen: true),
      ),
    );
  }

  Future<void> expectRootSignIn(WidgetTester tester, GoRouter router) async {
    expect(routerLocation(router), AppRoutes.signInPath);
    expect(tester.widget<SignInPage>(find.byType(SignInPage)).isRoot, isTrue);
    expect(find.byType(AppBanner), findsNothing, reason: 'no message');
    expect(router.canPop(), isFalse);
    // System back has nothing to return to: the shell is gone.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(routerLocation(router), AppRoutes.signInPath);
    expect(find.byType(ProfilePage), findsNothing);
  }

  testWidgets('Cancel keeps the student signed in on Profile', (
    tester,
  ) async {
    final router = await openProfile(tester);

    await tapSignOut(tester, en.signOutCancel);

    expect(routerLocation(router), AppTab.profile.path);
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(api.adapter.requests, isEmpty);
    expect(await const FlutterSecureStorage().readAll(), isNotEmpty);
  });

  testWidgets('confirming opens the root Sign in, with no message, and '
      'clears the device (US6 #3)', (tester) async {
    api.adapter.onPath(
      ApiEndpoints.authLogout,
      authFakeResponse('logout_with_token_302'),
    );
    final router = await openProfile(tester);

    await tapSignOut(tester, en.signOutConfirm);

    await expectRootSignIn(tester, router);
    await expectSignedOutDevice();
    final logout = api.adapter.requests.single;
    expect(logout.path, ApiEndpoints.authLogout);
    expect(logout.headers['Authorization'], 'Bearer ${sampleSession.token}');
  });

  testWidgets('offline, the result is the same, with no error (US6 #4)', (
    tester,
  ) async {
    api.adapter.onPath(
      ApiEndpoints.authLogout,
      const FakeResponse(throwType: DioExceptionType.connectionError),
    );
    final router = await openProfile(tester);

    await tapSignOut(tester, en.signOutConfirm);

    await expectRootSignIn(tester, router);
    await expectSignedOutDevice();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the push address read before the clear is the logout body '
      '(spec 008 T040)', (tester) async {
    api.adapter.onPath(
      ApiEndpoints.authLogout,
      authFakeResponse('logout_device_token_body_302'),
    );
    final router = await openProfile(tester);

    await tapSignOut(tester, en.signOutConfirm);

    await expectRootSignIn(tester, router);
    await expectSignedOutDevice();
    final index = api.adapter.requests.indexWhere(
      (r) => r.path == ApiEndpoints.authLogout,
    );
    expect(
      jsonDecode(utf8.decode(api.adapter.requestBodies[index])),
      fakePushAddress,
    );
  });
}
