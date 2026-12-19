// A guest goes through every tab and the bell, then signs in from
// Applications (spec 005 US8 #1–#5 and #7, T065), on the app's real router
// with the real auth pages over stub use cases.
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/guest_tab_prompt.dart';
import 'package:apply_uni_app/app/router/notifications_guest_page.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/applications_page.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/features/settings/presentation/pages/guest_settings_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_profile.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_applications.dart';
import '../../helpers/no_documents.dart';
import '../../helpers/no_saved.dart';
import '../../helpers/pump_app.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

void main() {
  late AuthBloc authBloc;
  late GoRouter router;

  setUp(() {
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivity);
    registerFakeExplore();
    registerNoSaved();
    registerNoDocuments();
    registerFakeProfile();
    registerNoApplications();
    registerFakeSignIn(sl);
  });

  tearDown(sl.reset);

  /// The app's router as a guest after a cold start.
  Future<void> pumpApp(WidgetTester tester) async {
    authBloc = testAuthBloc(const AuthState.guest());
    addTearDown(authBloc.close);
    final refresh = AuthRefresh(authBloc);
    addTearDown(refresh.dispose);
    router = AppRouter.create(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
      guards: [
        AuthGuard(
          authState: () => authBloc.state,
          onboarding: OnboardingStatus(seen: true),
          isDevFlavor: false,
        ),
      ],
      refreshListenable: refresh,
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: authBloc, child: app),
    );
  }

  String location() => router.routerDelegate.currentConfiguration.uri.path;

  int selectedTab(WidgetTester tester) =>
      tester.widget<AppTabBar>(find.byType(AppTabBar)).currentIndex;

  Future<void> tapTab(WidgetTester tester, AppTab tab) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(tab.label(_en)),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// A guest never sees the session-expired note (A.10) nor a sign-out
  /// (US8 #7; 003 FR-042).
  void expectNoExpiryOrSignOut() {
    expect(find.text(_en.signInExpiredBannerTitle), findsNothing);
    expect(find.text(_en.errorUnauthorized), findsNothing);
    expect(find.text(_en.profileSignOut), findsNothing);
  }

  testWidgets('a guest opens Saved, Applications and Profile (G.4, G.5, '
      'G.7, each tab highlighted) and the bell (G.6), then signs in from '
      'Applications and lands there signed in', (tester) async {
    await pumpApp(tester);
    expect(location(), AppRoutes.explorePath);
    expect(find.byType(ExplorePage), findsOneWidget);
    expectNoExpiryOrSignOut();

    // G.4 and G.5: the tab's prompt, the tab bar kept with the tab active.
    for (final tab in [AppTab.saved, AppTab.applications]) {
      await tapTab(tester, tab);
      expect(location(), tab.path);
      expect(selectedTab(tester), tab.index);
      expect(
        tester.widget<GuestTabPrompt>(find.byType(GuestTabPrompt)).tab,
        tab,
      );
      expectNoExpiryOrSignOut();
    }

    // ST.2.
    await tapTab(tester, AppTab.profile);
    expect(location(), AppTab.profile.path);
    expect(selectedTab(tester), AppTab.profile.index);
    expect(find.byType(GuestSettingsPage), findsOneWidget);
    expect(find.byType(GuestTabPrompt), findsNothing);
    expectNoExpiryOrSignOut();

    // G.6 from the bell, over the tabs; back returns to Explore.
    await tapTab(tester, AppTab.explore);
    await tester.tap(find.bySemanticsLabel(_en.notificationsLabel));
    await tester.pumpAndSettle();
    // Pushed: the top screen's location, not the delegate's base route.
    expect(router.routerDelegate.state.uri.path, AppRoutes.notificationsPath);
    expect(find.byType(NotificationsGuestPage), findsOneWidget);
    expect(find.text(_en.guestNotificationsTitle), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);
    expectNoExpiryOrSignOut();
    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.explorePath);
    expect(selectedTab(tester), AppTab.explore.index);

    // Sign in from Applications: back there, signed in (US8 #5).
    await tapTab(tester, AppTab.applications);
    await tester.tap(find.widgetWithText(AppButton, _en.guestPromptSignIn));
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
    expect(
      router.routerDelegate.state.uri.toString(),
      AppRoutes.withFrom(AppRoutes.signInPath, AppTab.applications.path),
    );
    expectNoExpiryOrSignOut();

    authBloc.add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();

    expect(location(), AppTab.applications.path);
    expect(find.byType(SignInPage), findsNothing);
    expect(selectedTab(tester), AppTab.applications.index);
    expect(find.byType(GuestTabPrompt), findsNothing);
    // Signed in, the tab is the student's own Applications page.
    expect(find.byType(ApplicationsPage), findsOneWidget);
    expect(find.byType(TabPlaceholderPage), findsNothing);
    expect(find.text(_en.signInExpiredBannerTitle), findsNothing);
  });

  testWidgets('a guest signs in from ST.2 and lands back on Profile, signed '
      'in with the profile page (spec 009 FR-058)', (tester) async {
    await pumpApp(tester);
    await tapTab(tester, AppTab.profile);
    expect(find.byType(GuestSettingsPage), findsOneWidget);

    final signIn = find.widgetWithText(AppButton, _en.guestPromptSignIn);
    await tester.tap(signIn);
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
    expect(
      router.routerDelegate.state.uri.toString(),
      AppRoutes.withFrom(AppRoutes.signInPath, AppTab.profile.path),
    );

    authBloc.add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();

    expect(location(), AppTab.profile.path);
    expect(find.byType(SignInPage), findsNothing);
    expect(selectedTab(tester), AppTab.profile.index);
    expect(find.byType(GuestSettingsPage), findsNothing);
    expect(find.byType(ProfilePage), findsOneWidget);
  });
}
