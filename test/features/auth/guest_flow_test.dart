import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/guest_profile_page.dart';
import 'package:apply_uni_app/app/router/guest_tab_prompt.dart';
import 'package:apply_uni_app/app/session_at_launch.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service_impl.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/profile_sign_out_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_http_client_adapter.dart';
import 'auth_api_harness.dart';
import 'auth_app_harness.dart';
import 'auth_fixtures.dart';

/// Browsing as a guest end to end (US8, T066): the real router, guard,
/// `AuthBloc`, pages, use cases, repositories, API stack, preferences and
/// secure-storage service, over an in-memory key store and a scripted
/// server.
void main() {
  final en = AppLocalizationsEn();
  late AuthApiHarness api;

  setUp(() async {
    api = AuthApiHarness();
    await registerAuthApp(api);
    // The real service, so "empty" means no keys at all (FR-042).
    FlutterSecureStorage.setMockInitialValues({});
    await sl.unregister<SecureStorageService>();
    sl.registerLazySingleton<SecureStorageService>(
      () => SecureStorageServiceImpl(storage: const FlutterSecureStorage()),
    );
    // A device past its first launch and Welcome: Sign in is the root.
    final preferences = sl<PreferencesService>();
    await preferences.markOnboardingSeen();
    await preferences.markFirstLaunchDone();
  });

  AuthState authState(WidgetTester tester) =>
      tester.element(find.byType(AppTabBar)).read<AuthBloc>().state;

  Future<Either<Failure, LaunchState>> relaunch() =>
      sl<RestoreSessionUseCase>()(const NoParams());

  Future<void> tapButton(WidgetTester tester, String label) async {
    final button = find.widgetWithText(AppButton, label);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, AppTab tab) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(tab.label(en)),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Boots the app the way bootstrap does: from what a launch finds.
  Future<GoRouter> launch(WidgetTester tester, {bool settle = true}) async {
    final found = (await relaunch()).getOrElse((_) => fail('no launch'));
    return bootAuthApp(
      tester,
      initial: SessionAtLaunch.from(found).authState,
      settle: settle,
    );
  }

  testWidgets('Sign in → Continue as guest → Explore, with nothing to go '
      'back to; the other tabs prompt, and nothing is stored (US8 #1, #2, '
      '#7)', (tester) async {
    final router = await launch(tester);
    expect(routerLocation(router), AppRoutes.signInPath);

    await tapButton(tester, en.authContinueAsGuest);

    expect(routerLocation(router), AppRoutes.explorePath);
    expect(router.canPop(), isFalse);
    expect(find.byType(SignInPage), findsNothing);
    expect(authState(tester), const AuthState.guest());
    expect(await sl<PreferencesService>().isGuestMode(), isTrue);

    for (final tab in [AppTab.saved, AppTab.applications]) {
      await openTab(tester, tab);
      expect(find.byType(GuestTabPrompt), findsOneWidget, reason: tab.name);
    }
    // Profile is G.7 since spec 005 (T062).
    await openTab(tester, AppTab.profile);
    expect(find.byType(GuestProfilePage), findsOneWidget);
    expect(find.byType(ProfileSignOutPage), findsNothing);
    expect(find.text(isolate(en.profileSignOut)), findsNothing);
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
    expect(api.adapter.requests, isEmpty);
  });

  testWidgets('a guest relaunches straight onto Explore (US8 #5, SC-011)', (
    tester,
  ) async {
    await sl<PreferencesService>().setGuestMode(value: true);

    final router = await launch(tester, settle: false);

    // The first frame is already Explore: no auth screen flashes first.
    expect(routerLocation(router), AppRoutes.explorePath);
    expect(find.byType(GuestTabPrompt), findsNothing);
    expect(find.text(en.tabExplore), findsWidgets);
    expect(find.byType(SignInPage), findsNothing);
    expect(find.byType(WelcomePage), findsNothing);
    await tester.pumpAndSettle();
    expect(routerLocation(router), AppRoutes.explorePath);
    expect(router.canPop(), isFalse);
    expect(authState(tester), const AuthState.guest());
  });

  testWidgets('a guest on a Sign in opened from a prompt → Continue as '
      'guest → Explore, with Sign in gone', (tester) async {
    await sl<PreferencesService>().setGuestMode(value: true);
    final router = await launch(tester);
    await openTab(tester, AppTab.saved);
    await tapButton(tester, en.guestPromptSignIn);
    expect(find.byType(SignInPage), findsOneWidget);

    await tapButton(tester, en.authContinueAsGuest);

    expect(routerLocation(router), AppRoutes.explorePath);
    expect(router.canPop(), isFalse);
    expect(find.byType(SignInPage), findsNothing);
    expect(authState(tester), const AuthState.guest());
  });

  testWidgets("a prompt's Sign in → signed in on that tab; a later "
      'sign-out relaunches on Sign in, not as a guest (US8 #3, #6)', (
    tester,
  ) async {
    api.adapter
      ..onPath(ApiEndpoints.authLogin, authFakeResponse('login_success_200'))
      ..onPath(
        ApiEndpoints.authLogout,
        authFakeResponse('logout_with_token_302'),
      );
    await sl<PreferencesService>().setGuestMode(value: true);
    final router = await launch(tester);
    await openTab(tester, AppTab.profile);

    await tapButton(tester, en.guestPromptSignIn);
    expect(find.byType(SignInPage), findsOneWidget);
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'student@example.com');
    await tester.enterText(fields.at(1), 'secret-pass');
    await tapButton(tester, en.signInButton);

    expect(routerLocation(router), AppTab.profile.path);
    expect(router.canPop(), isFalse, reason: 'Sign in is gone');
    expect(find.byType(SignInPage), findsNothing);
    expect(find.byType(ProfileSignOutPage), findsOneWidget);
    expect(await sl<PreferencesService>().isGuestMode(), isFalse);

    await tester.tap(find.text(isolate(en.profileSignOut)));
    await tester.pumpAndSettle();
    await tapButton(tester, en.signOutConfirm);
    expect(routerLocation(router), AppRoutes.signInPath);

    expect(
      await relaunch(),
      const Right<Failure, LaunchState>(
        SignedOutAtLaunch(onboardingSeen: true),
      ),
    );
  });

  testWidgets("a guest's rejected request (no token) ends no session and "
      'shows no message (spec edge case)', (tester) async {
    api.adapter.onPath(
      ApiEndpoints.universities,
      const FakeResponse(
        statusCode: 401,
        headers: {
          'www-authenticate': ['Bearer'],
        },
      ),
    );
    final expiries = <void>[];
    final listening = api.sessionExpired.stream.listen(expiries.add);
    addTearDown(listening.cancel);
    await sl<PreferencesService>().setGuestMode(value: true);
    final router = await launch(tester);

    // On the real event loop: dio's adapter work doesn't run on the test's
    // fake clock.
    final error = await tester.runAsync(
      () => api.client
          .get<Object?>(ApiEndpoints.universities, parse: (json) => json)
          .then<Object?>((_) => null, onError: (Object e) => e),
    );
    expect(error, isA<UnauthorizedException>());
    await tester.pumpAndSettle();

    expect(api.adapter.requests.single.headers['Authorization'], isNull);
    expect(expiries, isEmpty, reason: 'the real interceptor kept the latch');
    expect(authState(tester), const AuthState.guest());
    expect(routerLocation(router), AppRoutes.explorePath);
    expect(find.byType(AppBanner), findsNothing);
  });
}
