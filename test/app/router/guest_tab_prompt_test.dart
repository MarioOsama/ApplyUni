import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/guest_tab_prompt.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/app/router/tab_root_page.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/profile_sign_out_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_samples.dart';
import '../../features/auth/presentation/pages/auth_page_harness.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

/// The three tabs a guest can't use yet.
const List<AppTab> _promptTabs = [
  AppTab.saved,
  AppTab.applications,
  AppTab.profile,
];

/// The guest prompt (T063, FR-041) and the tab roots that show it.
void main() {
  late GoRouter router;

  /// Each tab's root as the app builds it ([TabRootPage]) at its path, and
  /// stand-ins for Sign in and Create account, in a router under
  /// [authState] and a connectivity cubit at [status].
  Future<void> pumpTabs(
    WidgetTester tester, {
    AuthState authState = const AuthState.guest(),
    AppTab start = AppTab.saved,
    Locale locale = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1,
    ConnectivityStatus status = ConnectivityStatus.online,
  }) async {
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(status: status),
    );
    router = GoRouter(
      initialLocation: start.path,
      routes: [
        // Explore's root is the catalogue page since spec 005, not a
        // TabRootPage (which asserts on it below).
        for (final tab in AppTab.values.where((t) => t != AppTab.explore))
          GoRoute(
            path: tab.path,
            builder: (_, _) => TabRootPage(
              tab: tab,
              flavor: Flavor.dev,
              errorReporter: MockErrorReporter(),
            ),
          ),
        for (final path in [AppRoutes.signInPath, AppRoutes.signUpPath])
          GoRoute(
            path: path,
            builder: (_, state) => Scaffold(body: Text(state.uri.toString())),
          ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      authState: authState,
      locale: locale,
      size: size,
      textScale: textScale,
      wrap: (app) => BlocProvider<ConnectivityCubit>.value(
        value: connectivity,
        child: app,
      ),
    );
  }

  String top() => router.routerDelegate.state.uri.toString();

  for (final locale in authLocales) {
    final l10n = lookupAppLocalizations(locale);
    for (final tab in _promptTabs) {
      final body = switch (tab) {
        AppTab.saved => l10n.guestPromptSavedBody,
        AppTab.applications => l10n.guestPromptApplicationsBody,
        _ => l10n.guestPromptProfileBody,
      };

      testWidgets('${locale.languageCode} ${tab.name}: the tab icon, the '
          'guest title, its own line, and both buttons', (tester) async {
        await pumpTabs(tester, start: tab, locale: locale);

        final state = tester.widget<AppEmptyState>(find.byType(AppEmptyState));
        expect(state.icon, tab.icon);
        expect(state.title, l10n.guestPromptTitle);
        expect(state.body, body);
        expect(state.primaryLabel, l10n.guestPromptSignIn);
        expect(state.secondaryLabel, l10n.guestPromptCreateAccount);
        expect(state.tone, AppEmptyTone.blush);
        expect(
          tester.widget<AppAppBar>(find.byType(AppAppBar)).title,
          tab.label(l10n),
        );
        // A guest has no account to sign out of (FR-042).
        expect(find.byType(ProfileSignOutPage), findsNothing);
        expect(find.text(l10n.profileSignOut), findsNothing);
      });

      testWidgets('${locale.languageCode} ${tab.name}: PTS 1 and 3, no '
          'overflow at 360 × 640 × 1.3, offline too; 48 × 48 labelled '
          'targets', (tester) async {
        await pumpTabs(
          tester,
          start: tab,
          locale: locale,
          size: authSmallPhone,
          textScale: authLargeTextScale,
          status: ConnectivityStatus.offline,
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(OfflineBanner), findsOneWidget);
        final create = find.widgetWithText(
          AppButton,
          l10n.guestPromptCreateAccount,
        );
        await tester.ensureVisible(create);
        await tester.pumpAndSettle();
        expectVisible(tester, create);
        await expectAccessibleTargets(tester);
      });
    }
  }

  for (final tab in _promptTabs) {
    testWidgets('${tab.name}: Sign in and Create account are pushed with '
        'the tab to return to, and back returns to it', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      await pumpTabs(tester, start: tab);

      for (final (label, path) in [
        (l10n.guestPromptSignIn, AppRoutes.signInPath),
        (l10n.guestPromptCreateAccount, AppRoutes.signUpPath),
      ]) {
        await tester.tap(find.widgetWithText(AppButton, label));
        await tester.pumpAndSettle();
        final pushed = AppRoutes.withFrom(path, tab.path);
        expect(top(), pushed);
        expect(find.text(pushed), findsOneWidget);
        expect(router.canPop(), isTrue, reason: 'pushed, not gone to');

        router.pop();
        await tester.pumpAndSettle();
        expect(top(), tab.path);
        expect(find.byType(GuestTabPrompt), findsOneWidget);
      }
    });
  }

  // Explore is the catalogue's page since spec 005 (open to guests, FR-040),
  // so TabRootPage never builds it.
  test('TabRootPage does not build Explore', () {
    expect(
      () => TabRootPage(
        tab: AppTab.explore,
        flavor: Flavor.dev,
        errorReporter: MockErrorReporter(),
      ),
      throwsAssertionError,
    );
  });

  testWidgets('signed in: the placeholders, and Profile is the sign-out '
      'page', (tester) async {
    await pumpTabs(
      tester,
      authState: const AuthState.authenticated(student: sampleStudent),
    );
    expect(find.byType(TabPlaceholderPage), findsOneWidget);
    expect(find.byType(GuestTabPrompt), findsNothing);

    router.go(AppTab.profile.path);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileSignOutPage), findsOneWidget);
  });

  test('Explore has no prompt', () {
    expect(() => GuestTabPrompt(tab: AppTab.explore), throwsAssertionError);
  });
}
