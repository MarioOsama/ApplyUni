import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/guest_tab_prompt.dart';
import 'package:apply_uni_app/app/session_at_launch.dart';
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
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/features/settings/presentation/pages/guest_settings_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_explore.dart';
import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fake_push_address_source.dart';
import '../catalogue/catalogue_fixtures.dart';
import 'auth_api_harness.dart';
import 'auth_app_harness.dart';
import 'auth_fixtures.dart';

/// The catalogue requests Explore sends.
const List<String> _cataloguePaths = [
  ApiEndpoints.universities,
  '/api/departments',
  '/api/degrees',
  '/api/programs',
];

/// Browsing as a guest end to end (003 US8, T066; 005 US9, T066): the real
/// router, guard, `AuthBloc`, pages, use cases, repositories, API stack,
/// preferences and secure-storage service, over an in-memory key store and
/// a scripted server. Explore is the real catalogue (spec 005) over its
/// captured replies.
void main() {
  final en = AppLocalizationsEn();
  late AuthApiHarness api;
  late FakePushAddressSource pushSource;

  setUp(() async {
    api = AuthApiHarness();
    pushSource = FakePushAddressSource();
    await registerAuthApp(api, pushAddressSource: pushSource);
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
    // The real Explore in place of the auth harness's fake, answered with
    // the captured catalogue.
    await unregisterFakeExplore();
    registerCatalogueDependencies(sl);
    api.adapter
      ..onPath(
        ApiEndpoints.universities,
        catalogueResponse('universities_all_200'),
      )
      ..onPath('/api/departments', catalogueResponse('departments_list_200'))
      ..onPath('/api/degrees', catalogueResponse('degrees_list_200'))
      ..onPath('/api/programs', catalogueResponse('programs_page1_200'));
  });

  /// Explore shows the catalogue from `universities_all_200.json`, asked
  /// for with no token, as a guest has none.
  void expectCatalogue() {
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(find.text(en.exploreSeeAll(28)), findsOneWidget);
    final requests = api.adapter.requests;
    expect(
      requests.map((r) => r.uri.path),
      contains(ApiEndpoints.universities),
    );
    for (final request in requests) {
      expect(_cataloguePaths, contains(request.uri.path));
      expect(request.headers['Authorization'], isNull);
    }
  }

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

  /// A text link, such as Sign in's "Create an account" (A.5), not a button.
  Future<void> tapLink(WidgetTester tester, String label) async {
    final link = find.text(label);
    await tester.ensureVisible(link);
    await tester.tap(link);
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

  testWidgets('Continue as guest never asks for or sends a push address, '
      'and a relaunch as a guest does not either (spec 008 T043, FR-032)', (
    tester,
  ) async {
    final router = await launch(tester);
    await tapButton(tester, en.authContinueAsGuest);
    expect(routerLocation(router), AppRoutes.explorePath);

    // Neither the sign-in's address (`addressForSignIn`) nor the "in use"
    // mark (`markAddressInUse`) is touched, and no login or logout is sent.
    expect(pushSource.events, isEmpty);
    expect(pushSource.timeouts, isEmpty);
    expect(
      api.adapter.requests.map((r) => r.uri.path),
      isNot(
        anyOf(
          contains(ApiEndpoints.authLogin),
          contains(ApiEndpoints.authLogout),
        ),
      ),
    );

    // The app starts again as a guest.
    final again = await launch(tester);
    expect(routerLocation(again), AppRoutes.explorePath);
    expect(pushSource.events, isEmpty);
  });

  testWidgets('Sign in → Continue as guest → Explore with the real '
      'catalogue, with nothing to go back to; the other tabs prompt, and '
      'nothing is stored (003 US8 #1, #2, #7; 005 US9 #1)', (tester) async {
    final router = await launch(tester);
    expect(routerLocation(router), AppRoutes.signInPath);

    await tapButton(tester, en.authContinueAsGuest);

    expect(routerLocation(router), AppRoutes.explorePath);
    expect(router.canPop(), isFalse);
    expect(find.byType(SignInPage), findsNothing);
    expect(authState(tester), const AuthState.guest());
    expect(await sl<PreferencesService>().isGuestMode(), isTrue);
    expectCatalogue();

    for (final tab in [AppTab.saved, AppTab.applications]) {
      await openTab(tester, tab);
      expect(find.byType(GuestTabPrompt), findsOneWidget, reason: tab.name);
    }
    // Profile is ST.2 since spec 009 (T058).
    await openTab(tester, AppTab.profile);
    expect(find.byType(GuestSettingsPage), findsOneWidget);
    expect(find.byType(ProfilePage), findsNothing);
    expect(find.text(isolate(en.profileSignOut)), findsNothing);
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
    // Back on Explore, the catalogue is still there; only it was asked
    // for, with no token: no auth request.
    await openTab(tester, AppTab.explore);
    expectCatalogue();
  });

  testWidgets('Sign in → Create account → Continue as guest → Explore with '
      'the real catalogue, with nothing to go back to (005 US9 #1)', (
    tester,
  ) async {
    final router = await launch(tester);
    await tapLink(tester, en.signInCreateAccountLink);
    expect(routerLocation(router), AppRoutes.signUpPath);

    await tapButton(tester, en.authContinueAsGuest);

    expect(routerLocation(router), AppRoutes.explorePath);
    expect(router.canPop(), isFalse);
    expect(authState(tester), const AuthState.guest());
    expect(await sl<PreferencesService>().isGuestMode(), isTrue);
    expectCatalogue();
  });

  testWidgets('a guest relaunches straight onto Explore, which loads the '
      'catalogue (003 US8 #5, SC-011; 005 US9 #2)', (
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
    expectCatalogue();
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
      'sign-out lands and relaunches on Sign in, not as a guest (003 US8 #3, '
      '#6; 005 US9 #3, #4)', (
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
    expectCatalogue();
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
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(await sl<PreferencesService>().isGuestMode(), isFalse);

    await tester.ensureVisible(find.text(isolate(en.profileSignOut)));
    await tester.tap(find.text(isolate(en.profileSignOut)));
    await tester.pumpAndSettle();
    await tapButton(tester, en.signOutConfirm);
    expect(routerLocation(router), AppRoutes.signInPath);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.byType(ExplorePage), findsNothing);
    expect(await sl<PreferencesService>().isGuestMode(), isFalse);

    expect(
      await relaunch(),
      const Right<Failure, LaunchState>(
        SignedOutAtLaunch(onboardingSeen: true),
      ),
    );
  });

  testWidgets("a guest's rejected request (no token) ends no session: "
      "Explore's error state with Try again, never the session-expired "
      'message (003 and 005 spec edge case)', (tester) async {
    // Prod's universities list, which still needs a session (CLAUDE.md §15).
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

    final rejected = api.adapter.requests.where(
      (r) => r.uri.path == ApiEndpoints.universities,
    );
    expect(rejected, isNotEmpty);
    for (final request in rejected) {
      expect(request.headers['Authorization'], isNull);
    }
    expect(expiries, isEmpty, reason: 'the real interceptor kept the latch');
    expect(authState(tester), const AuthState.guest());
    expect(routerLocation(router), AppRoutes.explorePath);
    expect(find.byType(AppErrorState), findsOneWidget);
    expect(find.text(en.exploreLoadErrorTitle), findsOneWidget);
    expect(
      find.widgetWithText(AppButton, en.catalogueTryAgain),
      findsOneWidget,
    );
    expect(find.text(en.errorUnauthorized), findsNothing);
    expect(find.text(en.signInExpiredBannerTitle), findsNothing);
    expect(find.byType(AppBanner), findsNothing);
  });
}
