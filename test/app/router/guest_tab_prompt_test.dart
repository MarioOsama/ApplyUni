import 'package:apply_uni_app/app/di/injection.dart';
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
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/applications_page.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/features/settings/presentation/pages/guest_settings_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_samples.dart';
import '../../features/auth/presentation/pages/auth_page_harness.dart';
import '../../helpers/fake_profile.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_applications.dart';
import '../../helpers/no_documents.dart';
import '../../helpers/pump_app.dart';

/// The guest tabs with a prompt: Saved (G.4) and Applications (G.5).
const List<AppTab> _promptTabs = [AppTab.saved, AppTab.applications];

/// The guest prompt (spec 005 T062, US8; was 003 FR-041) and the tab roots
/// that show it.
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
    // A signed-in Profile makes its own cubit from the locator (spec 009).
    registerFakeProfile();
    addTearDown(sl.reset);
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
      wrap: (app) => MultiBlocProvider(
        providers: [
          BlocProvider<ConnectivityCubit>.value(value: connectivity),
          // The shell's, for a signed-in Applications tab (spec 007 US1);
          // lazy, so a guest never makes it.
          BlocProvider<ApplicationsCubit>(
            create: (_) => noApplicationsCubit(),
          ),
          // Likewise for a signed-in Profile's "My documents" row (spec 007
          // US4).
          BlocProvider<DocumentsSummaryCubit>(
            create: (_) => noDocumentsCubit(),
          ),
        ],
        child: app,
      ),
    );
  }

  String top() => router.routerDelegate.state.uri.toString();

  for (final locale in authLocales) {
    final l10n = lookupAppLocalizations(locale);
    for (final tab in _promptTabs) {
      final isSaved = tab == AppTab.saved;
      final code = locale.languageCode;

      testWidgets('$code ${tab.name}: the frame — the tab and what it holds '
          'on the bar, the tab icon, its title and body, and both '
          'buttons', (tester) async {
        await pumpTabs(tester, start: tab, locale: locale);

        final bar = tester.widget<AppAppBar>(find.byType(AppAppBar));
        expect(bar.title, tab.label(l10n));
        expect(
          bar.subtitle,
          isSaved ? l10n.guestSavedEyebrow : l10n.guestApplicationsEyebrow,
        );
        final state = tester.widget<AppEmptyState>(find.byType(AppEmptyState));
        expect(state.icon, tab.icon);
        expect(
          state.title,
          isSaved ? l10n.guestSavedTitle : l10n.guestApplicationsTitle,
        );
        expect(
          state.body,
          isSaved ? l10n.guestSavedBody : l10n.guestApplicationsBody,
        );
        expect(state.primaryLabel, l10n.guestPromptSignIn);
        expect(state.secondaryLabel, l10n.accountPromptCreateAccount);
        expect(state.tone, AppEmptyTone.blush);
        // The frame places the message at the top of the body.
        expect(
          tester.getTopLeft(find.byType(AppEmptyState)).dy,
          lessThan(tester.getBottomLeft(find.byType(AppAppBar)).dy + 40),
        );
        // A guest has no account to sign out of (003 FR-042).
        expect(find.byType(ProfilePage), findsNothing);
        expect(find.text(l10n.profileSignOut), findsNothing);
      });

      testWidgets('$code ${tab.name}: PTS 1, 3 and 4 — no overflow at '
          '360 × 640 × 1.3, offline too; 48 × 48 labelled targets; no '
          'empty or "null" text', (tester) async {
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
          l10n.accountPromptCreateAccount,
        );
        await tester.ensureVisible(create);
        await tester.pumpAndSettle();
        expectVisible(tester, create);
        await expectAccessibleTargets(tester);
        expect(find.textContaining('null'), findsNothing);
        final texts = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
        expect(texts.where((t) => t.trim().isEmpty), isEmpty);
      });
    }
  }

  for (final tab in _promptTabs) {
    testWidgets('${tab.name}: Sign in and Create an account are pushed with '
        'the tab to return to, and back returns to it', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      await pumpTabs(tester, start: tab);

      for (final (label, path) in [
        (l10n.guestPromptSignIn, AppRoutes.signInPath),
        (l10n.accountPromptCreateAccount, AppRoutes.signUpPath),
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

  testWidgets("a guest's Profile is ST.2, not a prompt", (tester) async {
    await pumpTabs(tester, start: AppTab.profile);
    expect(find.byType(GuestSettingsPage), findsOneWidget);
    expect(find.byType(GuestTabPrompt), findsNothing);
    expect(find.byType(ProfilePage), findsNothing);
  });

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

  testWidgets(
    'signed in: the Applications page, and Profile is the sign-out '
    'page',
    (tester) async {
      // Saved and Applications are their own pages since specs 006 and 007
      // (tab_root_page_test.dart).
      await pumpTabs(
        tester,
        authState: const AuthState.authenticated(student: sampleStudent),
        start: AppTab.applications,
      );
      expect(find.byType(ApplicationsPage), findsOneWidget);
      expect(find.byType(TabPlaceholderPage), findsNothing);
      expect(find.byType(GuestTabPrompt), findsNothing);

      router.go(AppTab.profile.path);
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.byType(GuestSettingsPage), findsNothing);
    },
  );

  test('Explore and Profile have no prompt', () {
    expect(() => GuestTabPrompt(tab: AppTab.explore), throwsAssertionError);
    expect(() => GuestTabPrompt(tab: AppTab.profile), throwsAssertionError);
  });
}
