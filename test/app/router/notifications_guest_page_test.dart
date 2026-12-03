import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/notifications_placeholder_page.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/presentation/pages/auth_page_harness.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const AuthState _signedIn = AuthState.authenticated(student: sampleStudent);

/// `/notifications` until spec 010: G.6 for a guest, N.1 signed in (spec
/// 005 T063, US8 #2, FR-031).
void main() {
  late GoRouter router;

  /// The page at `/notifications`, pushed over an Explore stand-in unless
  /// [first], with Sign in and Create account stand-ins.
  Future<void> pumpPage(
    WidgetTester tester, {
    AuthState authState = const AuthState.guest(),
    Locale locale = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1,
    bool first = false,
  }) async {
    Widget location(BuildContext _, GoRouterState state) =>
        Scaffold(body: Text('at ${state.uri}'));
    router = GoRouter(
      initialLocation: first
          ? AppRoutes.notificationsPath
          : AppRoutes.explorePath,
      routes: [
        GoRoute(path: AppRoutes.explorePath, builder: location),
        GoRoute(
          path: AppRoutes.notificationsPath,
          builder: (_, _) => const NotificationsPlaceholderPage(),
        ),
        GoRoute(path: AppRoutes.signInPath, builder: location),
        GoRoute(path: AppRoutes.signUpPath, builder: location),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      authState: authState,
      locale: locale,
      size: size,
      textScale: textScale,
    );
    if (!first) {
      unawaited(router.push(AppRoutes.notificationsPath));
      await tester.pumpAndSettle();
    }
  }

  String top() => router.routerDelegate.state.uri.toString();

  AppEmptyState state(WidgetTester tester) =>
      tester.widget<AppEmptyState>(find.byType(AppEmptyState));

  void expectCleanText(WidgetTester tester) {
    expect(find.textContaining('null'), findsNothing);
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
    expect(texts.where((t) => t.trim().isEmpty), isEmpty);
  }

  for (final locale in authLocales) {
    final l10n = lookupAppLocalizations(locale);
    final code = locale.languageCode;

    testWidgets('$code guest: G.6 — the bar, the bell, why an account '
        'helps, Sign in and Create an account', (tester) async {
      await pumpPage(tester, locale: locale);

      expect(
        tester.widget<AppAppBar>(find.byType(AppAppBar)).title,
        l10n.notificationsLabel,
      );
      final g6 = state(tester);
      expect(g6.icon, AppIcons.bell);
      expect(g6.title, l10n.guestNotificationsTitle);
      expect(g6.body, l10n.guestNotificationsBody);
      expect(g6.primaryLabel, l10n.guestPromptSignIn);
      expect(g6.secondaryLabel, l10n.accountPromptCreateAccount);
      expect(g6.tone, AppEmptyTone.blush);
    });

    testWidgets('$code signed in: N.1 — on their way, "Back to Explore" '
        'only; no list', (tester) async {
      await pumpPage(tester, authState: _signedIn, locale: locale);

      final n1 = state(tester);
      expect(n1.icon, AppIcons.bell);
      expect(n1.title, l10n.notificationsSoonTitle);
      expect(n1.body, l10n.notificationsSoonBody);
      expect(n1.primaryLabel, l10n.catalogueBackToExplore);
      expect(n1.secondaryLabel, isNull);
      expect(find.byType(AppNotificationRow), findsNothing);
      expect(find.text(l10n.guestPromptSignIn), findsNothing);
    });

    for (final authState in [const AuthState.guest(), _signedIn]) {
      final who = authState.isSignedIn ? 'signed in' : 'guest';
      testWidgets('$code $who: PTS 1, 3 and 4 at 360 × 640 × 1.3', (
        tester,
      ) async {
        await pumpPage(
          tester,
          authState: authState,
          locale: locale,
          size: authSmallPhone,
          textScale: authLargeTextScale,
        );
        expect(tester.takeException(), isNull);
        final last = find.widgetWithText(
          AppButton,
          authState.isSignedIn
              ? l10n.catalogueBackToExplore
              : l10n.accountPromptCreateAccount,
        );
        await tester.ensureVisible(last);
        await tester.pumpAndSettle();
        expectVisible(tester, last);
        await expectAccessibleTargets(tester);
        expectCleanText(tester);
      });
    }
  }

  for (final (label, path) in [
    (_en.guestPromptSignIn, AppRoutes.signInPath),
    (_en.accountPromptCreateAccount, AppRoutes.signUpPath),
  ]) {
    testWidgets('guest: "$label" pushes $path with from=/notifications; '
        'back returns to G.6', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.widgetWithText(AppButton, label));
      await tester.pumpAndSettle();

      final pushed = AppRoutes.withFrom(path, AppRoutes.notificationsPath);
      expect(top(), pushed);
      expect(find.text('at $pushed'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(top(), AppRoutes.notificationsPath);
      expect(state(tester).title, _en.guestNotificationsTitle);
    });
  }

  testWidgets('signed in: "Back to Explore" opens Explore', (tester) async {
    await pumpPage(tester, authState: _signedIn, first: true);
    await tester.tap(
      find.widgetWithText(AppButton, _en.catalogueBackToExplore),
    );
    await tester.pumpAndSettle();
    expect(top(), AppRoutes.explorePath);
    expect(router.canPop(), isFalse);
  });

  testWidgets("the bar's back pops to what was below", (tester) async {
    await pumpPage(tester);
    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();
    expect(top(), AppRoutes.explorePath);
    expect(find.byType(NotificationsPlaceholderPage), findsNothing);
  });

  testWidgets("the bar's back opens Explore when the page is the first one", (
    tester,
  ) async {
    await pumpPage(tester, first: true);
    expect(router.canPop(), isFalse);
    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();
    expect(top(), AppRoutes.explorePath);
  });

  group("on the app's router", () {
    late AuthBloc authBloc;

    setUp(() {
      final connectivity = MockConnectivityCubit();
      whenListen(
        connectivity,
        const Stream<ConnectivityState>.empty(),
        initialState: const ConnectivityState(),
      );
      sl.registerFactory<ConnectivityCubit>(() => connectivity);
      registerFakeExplore();
      registerFakeSignIn(sl);
    });

    tearDown(sl.reset);

    testWidgets('a guest signs in from G.6 and comes back to '
        '/notifications signed in, showing N.1', (tester) async {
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
        wrap: (app) =>
            BlocProvider<AuthBloc>.value(value: authBloc, child: app),
      );
      expect(find.byType(ExplorePage), findsOneWidget);

      unawaited(router.push(AppRoutes.notificationsPath));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, _en.guestPromptSignIn));
      await tester.pumpAndSettle();
      expect(find.byType(SignInPage), findsOneWidget);
      expect(
        top(),
        AppRoutes.withFrom(AppRoutes.signInPath, AppRoutes.notificationsPath),
      );

      authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        AppRoutes.notificationsPath,
      );
      expect(find.byType(SignInPage), findsNothing);
      expect(state(tester).title, _en.notificationsSoonTitle);
    });
  });
}
