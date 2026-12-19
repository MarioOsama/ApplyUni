import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/route_guard.dart';
import 'package:apply_uni_app/app/router/shell_page.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/app/router/tab_root_page.dart';
import 'package:apply_uni_app/core/config/app_links.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/widgets/app_tab_bar.dart';
import 'package:apply_uni_app/core/widgets/offline_banner.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/account_created_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/how_it_works_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/sign_in_banner_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/recovery_test_setup.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../features/auth/sign_up_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_url_launcher.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_saved.dart';
import '../../helpers/pump_app.dart';

/// A guard whose decision is supplied by the test, and which records every
/// location the router consults it on.
class _FakeGuard implements RouteGuard {
  _FakeGuard(this._decide);

  final String? Function(GoRouterState state) _decide;

  final List<String> seen = [];

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    seen.add(state.uri.path);
    return _decide(state);
  }
}

/// Redirects only from home: redirecting every location would loop until
/// go_router's redirect limit.
String? Function(GoRouterState) _fromHomeTo(String target) =>
    (state) => state.uri.path == AppRoutes.homePath ? target : null;

const _devEntryKey = Key('devEntry');
const _devPageText = 'dev page';

/// Sub-screen text for [tab], so a test can tell which branch it opened in.
String _devSubText(AppTab tab) => '${tab.name} dev sub';

/// A stand-in for what `main_dev.dart` passes: one top-level page and one
/// sub-screen per tab, named as the real ones are.
DevRoutes _testDevRoutes() => DevRoutes(
  routes: [
    GoRoute(
      name: AppRoutes.devTools,
      path: AppRoutes.devToolsPath,
      builder: (_, _) => const Center(child: Text(_devPageText)),
    ),
  ],
  tabSubRoutes: (tab) => [
    GoRoute(
      name: AppRoutes.devTabSubOf(tab.routeName),
      path: AppRoutes.devTabSubPath,
      builder: (_, _) => Center(child: Text(_devSubText(tab))),
    ),
  ],
  entry: (_) => const SizedBox(key: _devEntryKey),
);

void main() {
  late MockConnectivityCubit connectivityCubit;

  // The shell builder reads its ConnectivityCubit from the service locator,
  // so each test registers a mock there and removes it after; otherwise the
  // next test's registration would fail as a duplicate.
  setUp(() {
    connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
    registerNoSaved();
  });

  tearDown(() async {
    await sl.unregister<ConnectivityCubit>();
    await unregisterFakeExplore();
    await unregisterNoSaved();
  });

  // One router per test: rootNavigatorKey is a static GlobalKey, so two
  // live routers would mount it twice. Prod by default, the shipping
  // config.
  GoRouter createRouter({
    Flavor flavor = Flavor.prod,
    List<RouteGuard> guards = const [],
    Listenable? refreshListenable,
    DevRoutes? dev,
  }) {
    final router = AppRouter.create(
      flavor: flavor,
      errorReporter: const NoopErrorReporter(),
      guards: guards,
      refreshListenable: refreshListenable,
      dev: dev,
    );
    addTearDown(router.dispose);
    return router;
  }

  String location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.path;

  TabPlaceholderPage placeholder(WidgetTester tester) =>
      tester.widget<TabPlaceholderPage>(find.byType(TabPlaceholderPage));

  // Explore's root is the catalogue since spec 005.
  ExplorePage explore(WidgetTester tester) =>
      tester.widget<ExplorePage>(find.byType(ExplorePage));

  group('AppRouter', () {
    testWidgets('launches on the Explore tab, inside the shell', (
      tester,
    ) async {
      final router = createRouter();
      await tester.pumpRouterApp(router);

      expect(location(router), AppRoutes.explorePath);
      expect(find.byType(ShellPage), findsOneWidget);
      expect(find.byType(ExplorePage), findsOneWidget);
      expect(
        tester.widget<AppTabBar>(find.byType(AppTabBar)).currentIndex,
        AppTab.explore.index,
      );
    });

    testWidgets('owns rootNavigatorKey as its root navigator', (tester) async {
      final router = createRouter();
      await tester.pumpRouterApp(router);

      expect(
        router.routerDelegate.navigatorKey,
        same(AppRouter.rootNavigatorKey),
      );
      expect(AppRouter.rootNavigatorKey.currentState, isNotNull);
    });

    for (final tab in AppTab.values) {
      testWidgets('${tab.path} shows the ${tab.name} root in branch '
          '${tab.index}', (tester) async {
        final router = createRouter();
        await tester.pumpRouterApp(router);

        router.go(tab.path);
        await tester.pumpAndSettle();

        expect(location(router), tab.path);
        if (tab == AppTab.explore) {
          expect(explore(tester).devEntry, isNull);
        } else {
          expect(placeholder(tester).tab, tab);
          expect(
            tester.widget<TabRootPage>(find.byType(TabRootPage)).flavor,
            Flavor.prod,
          );
          expect(placeholder(tester).devEntry, isNull);
        }
        expect(
          tester.widget<AppTabBar>(find.byType(AppTabBar)).currentIndex,
          tab.index,
        );
      });
    }

    testWidgets('the shell provides the ConnectivityCubit from the locator', (
      tester,
    ) async {
      final router = createRouter();
      await tester.pumpRouterApp(router);

      final page = tester.element(find.byType(ExplorePage));
      expect(BlocProvider.of<ConnectivityCubit>(page), same(connectivityCubit));
    });

    testWidgets('a tab shows the offline banner when offline', (tester) async {
      whenListen(
        connectivityCubit,
        const Stream<ConnectivityState>.empty(),
        initialState: const ConnectivityState(
          status: ConnectivityStatus.offline,
        ),
      );
      final router = createRouter();
      await tester.pumpRouterApp(router);

      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.text("You're offline"), findsOneWidget);
    });

    testWidgets('an unknown location shows NotFoundPage', (tester) async {
      final router = createRouter();
      await tester.pumpRouterApp(router);

      router.go('/does-not-exist');
      await tester.pumpAndSettle();

      expect(find.byType(NotFoundPage), findsOneWidget);
      expect(find.byType(ShellPage), findsNothing);
    });

    testWidgets('the guards decide on `/` first, before it redirects', (
      tester,
    ) async {
      final guard = _FakeGuard((_) => null);
      final router = createRouter(guards: [guard]);
      await tester.pumpRouterApp(router);

      // Spec 003's AuthGuard relies on this to make the launch decision.
      expect(guard.seen.first, AppRoutes.homePath);
      expect(location(router), AppRoutes.explorePath);
    });

    testWidgets('a guard redirect is followed to its target', (tester) async {
      final router = createRouter(guards: [_FakeGuard(_fromHomeTo('/x'))]);
      await tester.pumpRouterApp(router);

      // `/x` has no route, so the target is rendered by the error builder.
      expect(location(router), '/x');
      expect(find.byType(NotFoundPage), findsOneWidget);
    });

    testWidgets('with two guards, the first non-null result wins', (
      tester,
    ) async {
      final router = createRouter(
        guards: [_FakeGuard(_fromHomeTo('/x')), _FakeGuard(_fromHomeTo('/y'))],
      );
      await tester.pumpRouterApp(router);

      expect(location(router), '/x');
    });

    testWidgets('guards run in order: a null result defers to the next one', (
      tester,
    ) async {
      final router = createRouter(
        guards: [_FakeGuard((_) => null), _FakeGuard(_fromHomeTo('/y'))],
      );
      await tester.pumpRouterApp(router);

      expect(location(router), '/y');
    });

    testWidgets('a guard returning null does not redirect', (tester) async {
      final guard = _FakeGuard((_) => null);
      final router = createRouter(guards: [guard]);
      await tester.pumpRouterApp(router);

      expect(guard.seen, isNotEmpty);
      expect(location(router), AppRoutes.explorePath);
      expect(find.byType(ExplorePage), findsOneWidget);
    });

    testWidgets('a refreshListenable change re-evaluates the guards', (
      tester,
    ) async {
      final redirectEnabled = ValueNotifier<bool>(false);
      addTearDown(redirectEnabled.dispose);
      // Launch has already left `/` for Explore, so this guard redirects
      // from there.
      final guard = _FakeGuard(
        (state) =>
            redirectEnabled.value && state.uri.path == AppRoutes.explorePath
            ? '/x'
            : null,
      );
      final router = createRouter(
        guards: [guard],
        refreshListenable: redirectEnabled,
      );
      await tester.pumpRouterApp(router);
      expect(location(router), AppRoutes.explorePath);
      final callsBefore = guard.seen.length;

      redirectEnabled.value = true;
      await tester.pumpAndSettle();

      expect(guard.seen.length, greaterThan(callsBefore));
      expect(location(router), '/x');
      expect(find.byType(NotFoundPage), findsOneWidget);
    });

    group('deep links (FR-032)', () {
      testWidgets('a platform-pushed `/` opens Explore', (tester) async {
        final router = createRouter();
        await tester.pumpRouterApp(router);
        // Leave the shell first, so the push is what brings Explore back.
        router.go('/missing');
        await tester.pumpAndSettle();
        expect(find.byType(ExplorePage), findsNothing);

        await tester.binding.handlePushRoute(AppRoutes.homePath);
        await tester.pumpAndSettle();

        expect(location(router), AppRoutes.explorePath);
        expect(find.byType(ExplorePage), findsOneWidget);
      });

      testWidgets('a platform-pushed tab path opens that tab', (tester) async {
        final router = createRouter();
        await tester.pumpRouterApp(router);

        await tester.binding.handlePushRoute(AppRoutes.applicationsPath);
        await tester.pumpAndSettle();

        expect(location(router), AppRoutes.applicationsPath);
        expect(placeholder(tester).tab, AppTab.applications);
      });

      testWidgets('a platform-pushed unknown path shows NotFoundPage', (
        tester,
      ) async {
        final router = createRouter();
        await tester.pumpRouterApp(router);

        await tester.binding.handlePushRoute('/nope');
        await tester.pumpAndSettle();

        expect(location(router), '/nope');
        expect(find.byType(NotFoundPage), findsOneWidget);
      });
    });

    group('dev routes', () {
      test('are rejected outside the dev flavor', () {
        expect(
          () => AppRouter.create(
            flavor: Flavor.prod,
            errorReporter: const NoopErrorReporter(),
            dev: _testDevRoutes(),
          ),
          throwsA(isA<AssertionError>()),
        );
      });

      testWidgets('without them no placeholder gets a dev entry', (
        tester,
      ) async {
        final router = createRouter(flavor: Flavor.dev);
        await tester.pumpRouterApp(router);

        expect(explore(tester).devEntry, isNull);
        expect(find.byKey(_devEntryKey), findsNothing);
      });

      testWidgets('the placeholders show the dev entry', (tester) async {
        final router = createRouter(flavor: Flavor.dev, dev: _testDevRoutes());
        await tester.pumpRouterApp(router);

        expect(find.byKey(_devEntryKey), findsOneWidget);
      });

      testWidgets('a top-level dev route covers the tab bar', (tester) async {
        final router = createRouter(flavor: Flavor.dev, dev: _testDevRoutes());
        await tester.pumpRouterApp(router);

        router.go(AppRoutes.devToolsPath);
        await tester.pumpAndSettle();

        expect(find.text(_devPageText), findsOneWidget);
        expect(find.byType(AppTabBar), findsNothing);
      });

      for (final tab in AppTab.values) {
        testWidgets('the ${tab.name} sub-route opens inside its branch', (
          tester,
        ) async {
          final router = createRouter(
            flavor: Flavor.dev,
            dev: _testDevRoutes(),
          );
          await tester.pumpRouterApp(router);

          router.goNamed(AppRoutes.devTabSubOf(tab.routeName));
          await tester.pumpAndSettle();

          expect(location(router), '${tab.path}/${AppRoutes.devTabSubPath}');
          expect(find.text(_devSubText(tab)), findsOneWidget);
          expect(
            tester.widget<AppTabBar>(find.byType(AppTabBar)).currentIndex,
            tab.index,
          );
        });
      }
    });

    // The router as bootstrap wires it (T031).
    group('with the session guard', () {
      late AuthBloc authBloc;

      setUp(() {
        registerFakeSignIn(sl);
        registerFakeSignUp(sl);
        registerFakeRecovery(sl);
      });

      // App provides AuthBloc above the router; Sign in reads it.
      Widget withSession(Widget app) =>
          BlocProvider<AuthBloc>.value(value: authBloc, child: app);

      GoRouter createSessionRouter({
        Flavor flavor = Flavor.prod,
        DevRoutes? dev,
        AuthState initial = const AuthState.unauthenticated(),
      }) {
        authBloc = testAuthBloc(initial);
        addTearDown(authBloc.close);
        final refresh = AuthRefresh(authBloc);
        addTearDown(refresh.dispose);
        return createRouter(
          flavor: flavor,
          guards: [
            AuthGuard(
              authState: () => authBloc.state,
              // Seen: a first launch opens Welcome instead (rule 9).
              onboarding: OnboardingStatus(seen: true),
              isDevFlavor: flavor == Flavor.dev,
            ),
          ],
          refreshListenable: refresh,
          dev: dev,
        );
      }

      testWidgets('a cold start with no session lands on Sign in, outside '
          'the shell', (tester) async {
        final router = createSessionRouter();
        await tester.pumpRouterApp(router, wrap: withSession);

        expect(location(router), AppRoutes.signInPath);
        expect(find.byType(SignInPage), findsOneWidget);
        expect(find.byType(ShellPage), findsNothing);
      });

      // Each path, the page it opens and where it lands. A cold link to a
      // later reset step lands on its first step (FR-028);
      // recovery_routes_test.dart opens the step through the flow.
      final pages = <String, (Type, String)>{
        AppRoutes.welcomePath: (WelcomePage, AppRoutes.welcomePath),
        AppRoutes.howItWorksPath: (HowItWorksPage, AppRoutes.howItWorksPath),
        AppRoutes.signUpPath: (SignUpPage, AppRoutes.signUpPath),
        AppRoutes.signInPath: (SignInPage, AppRoutes.signInPath),
        AppRoutes.forgotPasswordPath: (
          ForgotPasswordEmailPage,
          AppRoutes.forgotPasswordPath,
        ),
        AppRoutes.forgotPasswordCodePath: (
          ForgotPasswordEmailPage,
          AppRoutes.forgotPasswordPath,
        ),
        AppRoutes.forgotPasswordNewPath: (
          ForgotPasswordEmailPage,
          AppRoutes.forgotPasswordPath,
        ),
        AppRoutes.forgotPasswordDonePath: (
          ForgotPasswordEmailPage,
          AppRoutes.forgotPasswordPath,
        ),
      };
      test('every auth route has a page here', () {
        expect(pages.keys.toSet(), AppRoutes.authPaths);
      });
      for (final MapEntry(key: path, value: (page, landsOn)) in pages.entries) {
        testWidgets('signed out, $path opens $page on the root navigator', (
          tester,
        ) async {
          final router = createSessionRouter();
          await tester.pumpRouterApp(router, wrap: withSession);

          router.go(path);
          await tester.pumpAndSettle();

          expect(location(router), landsOn);
          expect(find.byType(page), findsOneWidget);
          expect(find.byType(AppTabBar), findsNothing);
        });
      }

      testWidgets('Create account opens Terms and Privacy in an in-app '
          'browser view', (tester) async {
        final launcher = installFakeUrlLauncher();
        final router = createSessionRouter();
        await tester.pumpRouterApp(router, wrap: withSession);
        router.go(AppRoutes.signUpPath);
        await tester.pumpAndSettle();
        final en = AppLocalizationsEn();

        await tester.ensureVisible(find.text(en.signUpConsentPrivacy));
        await tester.tap(find.text(en.signUpConsentTerms));
        await tester.tap(find.text(en.signUpConsentPrivacy));
        await tester.pumpAndSettle();

        expect(
          [for (final (url, options) in launcher.launches) (url, options.mode)],
          [
            ('${AppLinks.terms}', PreferredLaunchMode.inAppBrowserView),
            ('${AppLinks.privacyPolicy}', PreferredLaunchMode.inAppBrowserView),
          ],
        );
        expect(find.text(en.linkOpenFailed), findsNothing);
      });

      testWidgets("a link the platform can't open shows the message", (
        tester,
      ) async {
        installFakeUrlLauncher().result = false;
        final router = createSessionRouter();
        await tester.pumpRouterApp(router, wrap: withSession);
        router.go(AppRoutes.signUpPath);
        await tester.pumpAndSettle();
        final en = AppLocalizationsEn();

        await tester.ensureVisible(find.text(en.signUpConsentTerms));
        await tester.tap(find.text(en.signUpConsentTerms));
        await tester.pumpAndSettle();

        expect(find.text(en.linkOpenFailed), findsOneWidget);
        expect(location(router), AppRoutes.signUpPath);
      });

      // How it works hands over with step=3; any other value shows none.
      for (final (query, step) in [
        ('?${AppRoutes.stepQuery}=3', SignUpPage.onboardingSteps),
        ('', null),
        ('?${AppRoutes.stepQuery}=2', null),
      ]) {
        testWidgets('${AppRoutes.signUpPath}$query passes step $step to '
            'Create account', (tester) async {
          final router = createSessionRouter();
          await tester.pumpRouterApp(router, wrap: withSession);

          router.go('${AppRoutes.signUpPath}$query');
          await tester.pumpAndSettle();

          expect(tester.widget<SignUpPage>(find.byType(SignUpPage)).step, step);
        });
      }

      testWidgets('in the dev flavor, Sign in shows the dev entry and the '
          'dev routes open while signed out', (tester) async {
        final router = createSessionRouter(
          flavor: Flavor.dev,
          dev: _testDevRoutes(),
        );
        await tester.pumpRouterApp(router, wrap: withSession);

        expect(location(router), AppRoutes.signInPath);
        expect(find.byKey(_devEntryKey), findsOneWidget);

        router.go(AppRoutes.devToolsPath);
        await tester.pumpAndSettle();

        expect(location(router), AppRoutes.devToolsPath);
        expect(find.text(_devPageText), findsOneWidget);
      });

      // Each notice shows once (spec edge cases): Sign in → Create account
      // → Sign in opens the second Sign in without it.
      for (final (name, initial) in [
        (
          'session-expired',
          const AuthState.unauthenticated(reason: UnauthReason.expired),
        ),
        (
          'account-created',
          const AuthState.unauthenticated(
            reason: UnauthReason.accountCreated,
            prefillEmail: 'student+003@example.com',
          ),
        ),
        (
          'password-updated (004)',
          const AuthState.unauthenticated(
            reason: UnauthReason.passwordReset,
            prefillEmail: 'student+003@example.com',
          ),
        ),
      ]) {
        testWidgets('the $name banner shows on one Sign in only', (
          tester,
        ) async {
          final router = createSessionRouter(initial: initial);
          await tester.pumpRouterApp(router, wrap: withSession);
          expect(find.byType(SignInBannerView), findsOneWidget);

          final createAccount = find.text('Create an account');
          await tester.ensureVisible(createAccount);
          await tester.tap(createAccount);
          await tester.pumpAndSettle();
          expect(location(router), startsWith(AppRoutes.signUpPath));

          unawaited(router.pushReplacement(AppRoutes.signInPath));
          await tester.pumpAndSettle();

          expect(find.byType(SignInPage), findsOneWidget);
          expect(find.byType(SignInBannerView), findsNothing);
          expect(find.text('student+003@example.com'), findsNothing);
          expect(authBloc.state, const AuthState.unauthenticated());
        });
      }

      testWidgets('signing in leaves Sign in for Explore', (tester) async {
        final router = createSessionRouter();
        await tester.pumpRouterApp(router, wrap: withSession);

        authBloc.add(AuthEvent.signedIn(sampleSession));
        await tester.pumpAndSettle();

        expect(location(router), AppRoutes.explorePath);
        expect(find.byType(ShellPage), findsOneWidget);
      });

      testWidgets('a new account shows Account created, outside the shell, '
          'and "Start exploring" opens Explore (rules 2 and 3)', (
        tester,
      ) async {
        final router = createSessionRouter();
        await tester.pumpRouterApp(router, wrap: withSession);

        authBloc.add(AuthEvent.accountCreated(sampleSession));
        await tester.pumpAndSettle();
        expect(location(router), AppRoutes.accountCreatedPath);
        expect(find.byType(AccountCreatedPage), findsOneWidget);
        expect(find.byType(AppTabBar), findsNothing);

        await tester.tap(find.text(AppLocalizationsEn().accountCreatedStart));
        await tester.pumpAndSettle();
        expect(location(router), AppRoutes.explorePath);
        expect(find.byType(AccountCreatedPage), findsNothing);
      });

      testWidgets('the return location survives Sign in ⇄ Create account, '
          'then opens once signed in', (tester) async {
        final router = createSessionRouter();
        await tester.pumpRouterApp(router, wrap: withSession);
        final en = AppLocalizationsEn();
        // With the query, which location() leaves out.
        String uri() =>
            router.routerDelegate.currentConfiguration.uri.toString();
        router.go('/sign-in?from=%2Fsaved');
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text(en.signInCreateAccountLink));
        await tester.tap(find.text(en.signInCreateAccountLink));
        await tester.pumpAndSettle();
        expect(uri(), '/sign-up?from=%2Fsaved');

        await tester.ensureVisible(find.text(en.signUpSignInLink));
        await tester.tap(find.text(en.signUpSignInLink));
        await tester.pumpAndSettle();
        expect(uri(), '/sign-in?from=%2Fsaved');

        authBloc.add(AuthEvent.signedIn(sampleSession));
        await tester.pumpAndSettle();
        expect(location(router), AppRoutes.savedPath);
      });

      testWidgets('"Start exploring" opens the screen the student came from', (
        tester,
      ) async {
        final router = createSessionRouter();
        await tester.pumpRouterApp(router, wrap: withSession);
        router.go(
          Uri(
            path: AppRoutes.signUpPath,
            queryParameters: {AppRoutes.fromQuery: AppRoutes.savedPath},
          ).toString(),
        );
        await tester.pumpAndSettle();

        authBloc.add(AuthEvent.accountCreated(sampleSession));
        await tester.pumpAndSettle();
        expect(location(router), AppRoutes.accountCreatedPath);

        await tester.tap(find.text(AppLocalizationsEn().accountCreatedStart));
        await tester.pumpAndSettle();
        expect(location(router), AppRoutes.savedPath);
      });
    });
  });
}
