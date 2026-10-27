import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_screen_exit.dart';
import 'package:apply_uni_app/app/router/auth_stub_page.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/account_created_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_placeholder_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// The auth screens' routes: top level, on the root navigator, outside the
/// shell (contracts/auth-routing.md). Each page is a stub until its story
/// builds it.
///
/// Sign in and Create account sit under an [AuthScreenExit], which leaves
/// them when the session changes in a way the guard can't act on.
abstract final class AuthRoutes {
  /// The routes, with the dev build's "Dev tools" entry from [dev].
  static List<RouteBase> routes(DevRoutes? dev) {
    GoRoute stub(
      String name,
      String path,
      IconData icon,
      String Function(AppLocalizations l10n) title,
    ) => GoRoute(
      name: name,
      path: path,
      builder: (context, _) {
        final l10n = context.l10n;
        return AuthStubPage(
          icon: icon,
          title: title(l10n),
          body: l10n.placeholderComingSoon,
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
      child: AuthScreenExit(
        child: SignInPage(
          isRoot: !router.canPop(),
          onBack: router.pop,
          onForgotPassword: () => router.push(AppRoutes.forgotPasswordPath),
          // Replaced, not pushed, so going back and forth doesn't stack up;
          // the return location goes along.
          onCreateAccount: () => router.pushReplacement(
            AppRoutes.withFrom(AppRoutes.signUpPath, from),
          ),
          onContinueAsGuest: () => _continueAsGuest(authBloc, router),
          devEntry: dev?.entry,
        ),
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
    final authBloc = context.read<AuthBloc>();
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
      child: AuthScreenExit(
        child: SignUpPage(
          isRoot: !router.canPop(),
          onBack: router.pop,
          // Replaced, not pushed, like Sign in's link to here.
          onSignIn: () => router.pushReplacement(
            AppRoutes.withFrom(AppRoutes.signInPath, from),
          ),
          onContinueAsGuest: () => _continueAsGuest(authBloc, router),
          openLink: (url) => launchUrl(url, mode: LaunchMode.inAppBrowserView),
          step: step,
          devEntry: dev?.entry,
        ),
      ),
    );
  }

  /// "Continue as guest" (FR-030). A signed-out student becomes a guest,
  /// and [AuthScreenExit] opens Explore once the state says so: going there
  /// first would meet the guard while still signed out. A guest (who opened
  /// Sign in from a prompt or a link) has no state to change, so Explore
  /// opens directly.
  static void _continueAsGuest(AuthBloc authBloc, GoRouter router) {
    if (authBloc.state.isGuest) {
      router.go(AppRoutes.explorePath);
    } else {
      authBloc.add(const AuthEvent.guestRequested());
    }
  }
}
