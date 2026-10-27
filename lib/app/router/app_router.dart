import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/auth_stub_page.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/app/router/route_guard.dart';
import 'package:apply_uni_app/app/router/shell_page.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/account_created_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_placeholder_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// Builds the app's [GoRouter]: the tabbed shell, the launch redirect and,
/// in the dev build only, the dev routes (contracts/app-shell.md).
///
/// Later specs plug in through [RouteGuard]s and a `refreshListenable`
/// without changing the route table. Any location without a route shows
/// [NotFoundPage].
abstract final class AppRouter {
  /// The root navigator's key, which the router created by [create] owns.
  ///
  /// It is static so flow and detail routes can set `parentNavigatorKey:
  /// AppRouter.rootNavigatorKey` and cover the tab bar (FR-034) without
  /// being handed the router. A [GlobalKey] can be mounted only once, so
  /// only one router from [create] may be on screen at a time; tests build
  /// one router per test and dispose it.
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  /// Creates the router, starting at [AppRoutes.homePath].
  ///
  /// [flavor] is passed to the pages that show flavor-dependent options,
  /// and [errorReporter] to the Profile tab placeholder's test error button,
  /// so no widget has to read either from the service locator.
  ///
  /// [guards] run on every navigation, in order, and the first non-null
  /// result is the redirect (see [RouteGuard]). When [refreshListenable]
  /// notifies, the guards run again on the current location; spec 003
  /// passes the session state here, so signing out leaves protected pages.
  ///
  /// [dev] adds the dev-only routes and the placeholders' "Dev tools"
  /// entry. Only `main_dev.dart` passes it (research R11), so it must be
  /// null in any other flavor.
  static GoRouter create({
    required Flavor flavor,
    required ErrorReporter errorReporter,
    List<RouteGuard> guards = const [],
    Listenable? refreshListenable,
    DevRoutes? dev,
  }) {
    assert(
      dev == null || flavor == Flavor.dev,
      'Dev routes are only for the dev flavor (FR-049).',
    );
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      // A route pushed by the platform (a deep link, `flutter run --route`)
      // takes precedence over this, which is what makes deep links open the
      // right page. Don't set overridePlatformDefaultLocation.
      initialLocation: AppRoutes.homePath,
      refreshListenable: refreshListenable,
      redirect: (context, state) {
        for (final guard in guards) {
          final target = guard.redirect(context, state);
          if (target != null) return target;
        }
        return null;
      },
      errorBuilder: (_, _) => const NotFoundPage(),
      routes: [
        // `/` stays the launch location so the guards above decide on it
        // first (spec 003's AuthGuard); only when they let it through does
        // this route-level redirect open the Explore tab (research R10).
        GoRoute(
          name: AppRoutes.home,
          path: AppRoutes.homePath,
          redirect: (_, _) => AppRoutes.explorePath,
        ),
        StatefulShellRoute.indexedStack(
          builder: (_, _, navigationShell) => BlocProvider<ConnectivityCubit>(
            // The only getIt call site: a route-scoped cubit (CLAUDE.md §4).
            // The shell provides it, so every tab page and sub-screen shares
            // one connectivity watcher for the shell's lifetime.
            create: (_) => sl<ConnectivityCubit>(),
            child: ShellPage(navigationShell: navigationShell),
          ),
          // AppTab's order is the branch order, which ShellPage relies on.
          branches: [
            for (final tab in AppTab.values)
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    name: tab.routeName,
                    path: tab.path,
                    builder: (_, _) => TabPlaceholderPage(
                      tab: tab,
                      flavor: flavor,
                      errorReporter: errorReporter,
                      devEntry: dev?.entry,
                    ),
                    // Nested, so the dev sub-screen opens inside the branch
                    // with the tab bar visible.
                    routes: dev?.tabSubRoutes(tab) ?? const [],
                  ),
                ],
              ),
          ],
        ),
        // The auth screens: top level, on the root navigator, outside the
        // shell (contracts/auth-routing.md).
        ..._authRoutes(dev),
        // Top level, on the root navigator, so they cover the tab bar.
        ...?dev?.routes,
      ],
    );
  }

  /// Sign in, with its form cubit and a connectivity watcher for the
  /// offline banner, both scoped to the route.
  ///
  /// The banner and the email prefill come from the session state, never
  /// from the URL, which must not carry an email (contracts/auth-routing.md).
  static Widget _signIn(
    BuildContext context,
    GoRouterState state,
    DevRoutes? dev,
  ) {
    final authBloc = context.read<AuthBloc>();
    final session = authBloc.state;
    final expired =
        state.uri.queryParameters[AppRoutes.reasonQuery] ==
            AppRoutes.reasonExpired ||
        (session is Unauthenticated && session.reason == UnauthReason.expired);
    final (banner, prefillEmail) = switch (session) {
      Unauthenticated(
        reason: UnauthReason.accountCreated,
        :final prefillEmail,
      ) =>
        (SignInBanner.accountCreated, prefillEmail),
      _ => (expired ? SignInBanner.expired : null, null),
    };
    final from = state.uri.queryParameters[AppRoutes.fromQuery];
    final router = GoRouter.of(context);
    return MultiBlocProvider(
      providers: [
        // The getIt call sites of this route (CLAUDE.md §4).
        BlocProvider<SignInCubit>(
          create: (_) {
            final cubit = sl<SignInCubit>();
            // Its first step is synchronous, so the page sees the prefill.
            unawaited(cubit.init(banner: banner, prefillEmail: prefillEmail));
            // The cubit has the notice now; a later Sign in opens without it.
            if (banner != null) {
              authBloc.add(const AuthEvent.signInNoticeShown());
            }
            return cubit;
          },
        ),
        BlocProvider<ConnectivityCubit>(create: (_) => sl<ConnectivityCubit>()),
      ],
      child: SignInPage(
        isRoot: !router.canPop(),
        onBack: router.pop,
        onForgotPassword: () => router.push(AppRoutes.forgotPasswordPath),
        // Replaced, not pushed, so going back and forth doesn't stack up;
        // the return location goes along.
        onCreateAccount: () =>
            router.pushReplacement(_withFrom(AppRoutes.signUpPath, from)),
        devEntry: dev?.entry,
      ),
    );
  }

  /// Create account, with its form cubit and a connectivity watcher for
  /// the offline banner, both scoped to the route.
  ///
  /// The "3 / 3" step shows only when How it works opened it with
  /// `step=3`. Terms and Privacy open in an in-app browser view
  /// (research R9).
  static Widget _signUp(
    BuildContext context,
    GoRouterState state,
    DevRoutes? dev,
  ) {
    final query = state.uri.queryParameters;
    final from = query[AppRoutes.fromQuery];
    final step = query[AppRoutes.stepQuery] == '${SignUpPage.onboardingSteps}'
        ? SignUpPage.onboardingSteps
        : null;
    final router = GoRouter.of(context);
    return MultiBlocProvider(
      providers: [
        // The getIt call sites of this route (CLAUDE.md §4).
        BlocProvider<SignUpCubit>(
          create: (_) {
            final cubit = sl<SignUpCubit>();
            unawaited(cubit.init());
            return cubit;
          },
        ),
        BlocProvider<ConnectivityCubit>(create: (_) => sl<ConnectivityCubit>()),
      ],
      child: SignUpPage(
        isRoot: !router.canPop(),
        onBack: router.pop,
        // Replaced, not pushed, like Sign in's link to here.
        onSignIn: () =>
            router.pushReplacement(_withFrom(AppRoutes.signInPath, from)),
        openLink: (url) => launchUrl(url, mode: LaunchMode.inAppBrowserView),
        step: step,
        devEntry: dev?.entry,
      ),
    );
  }

  /// [path] with the return location [from], when there is one.
  static String _withFrom(String path, String? from) => Uri(
    path: path,
    queryParameters: from == null ? null : {AppRoutes.fromQuery: from},
  ).toString();

  /// The auth routes. Each page is a stub until its story builds it.
  static List<RouteBase> _authRoutes(DevRoutes? dev) {
    GoRoute stub(
      String name,
      String path,
      IconData icon,
      String Function(AppLocalizations l10n) title, {
      String Function(AppLocalizations l10n)? body,
    }) => GoRoute(
      name: name,
      path: path,
      builder: (context, _) {
        final l10n = context.l10n;
        return AuthStubPage(
          icon: icon,
          title: title(l10n),
          body: body?.call(l10n) ?? l10n.placeholderComingSoon,
        );
      },
    );

    return [
      stub(
        AppRoutes.welcome,
        AppRoutes.welcomePath,
        AppIcons.graduationCap,
        (l10n) => l10n.welcomeStart,
      ),
      stub(
        AppRoutes.howItWorks,
        AppRoutes.howItWorksPath,
        AppIcons.info,
        (l10n) => l10n.howItWorksTitle,
      ),
      GoRoute(
        name: AppRoutes.signUp,
        path: AppRoutes.signUpPath,
        builder: (context, state) => _signUp(context, state, dev),
      ),
      GoRoute(
        name: AppRoutes.accountCreated,
        path: AppRoutes.accountCreatedPath,
        builder: (_, _) => const AccountCreatedPage(),
      ),
      GoRoute(
        name: AppRoutes.signIn,
        path: AppRoutes.signInPath,
        builder: (context, state) => _signIn(context, state, dev),
      ),
      GoRoute(
        name: AppRoutes.forgotPassword,
        path: AppRoutes.forgotPasswordPath,
        builder: (context, _) => ForgotPasswordPlaceholderPage(
          // Opened from a link with nothing below it, back leads to Sign in.
          onBack: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.signInPath),
        ),
      ),
    ];
  }
}
