import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_screen_exit.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/app/router/ends_onboarding.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/recovery_email_handoff.dart';
import 'package:apply_uni_app/app/router/recovery_routes.dart';
import 'package:apply_uni_app/app/router/sign_in_notice_refresh.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/account_created_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/how_it_works_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/account_deleted_notice.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// The auth screens' routes: top level, on the root navigator, outside the
/// shell (contracts/auth-routing.md).
///
/// Sign in and Create account sit under an [AuthScreenExit], which leaves
/// them when the session changes in a way the guard can't act on, and an
/// [EndsOnboarding], which marks [OnboardingStatus] as seen.
abstract final class AuthRoutes {
  /// The routes, with the dev build's "Dev tools" entry from [dev].
  ///
  /// Reaching Sign in or Create account marks [onboarding] as seen. Without
  /// it (routers built without a session, in tests) nothing is marked.
  ///
  /// [recoveryEmail] is the hand-off Sign in fills and the reset flow
  /// empties; the router passes the one it shares with the link screens
  /// (spec 009), and without it the routes make their own.
  static List<RouteBase> routes(
    DevRoutes? dev, {
    OnboardingStatus? onboarding,
    RecoveryEmailHandoff? recoveryEmail,
  }) {
    Widget endsOnboarding(Widget child) => onboarding == null
        ? child
        : EndsOnboarding(onboarding: onboarding, child: child);
    // One per router: Sign in fills it, the reset flow empties it.
    final handoff = recoveryEmail ?? RecoveryEmailHandoff();

    return [
      GoRoute(
        name: AppRoutes.welcome,
        path: AppRoutes.welcomePath,
        builder: (context, _) {
          final router = GoRouter.of(context);
          // The getIt call sites of this route (CLAUDE.md §4): the provider
          // buttons and the connectivity that disables them offline.
          return MultiBlocProvider(
            providers: [
              BlocProvider<SocialSignInCubit>(
                create: (_) => sl<SocialSignInCubit>(),
              ),
              BlocProvider<ConnectivityCubit>(
                create: (_) => sl<ConnectivityCubit>(),
              ),
            ],
            child: AccountDeletedNotice(
              child: WelcomePage(
                onStart: () => unawaited(router.push(AppRoutes.howItWorksPath)),
                onHaveAccount: () =>
                    unawaited(router.push(AppRoutes.signInPath)),
                onSocialPending: _openPending(router, null),
              ),
            ),
          );
        },
      ),
      GoRoute(
        name: AppRoutes.howItWorks,
        path: AppRoutes.howItWorksPath,
        builder: (context, _) {
          final router = GoRouter.of(context);
          return HowItWorksPage(
            // Opened from a link with nothing below it, back leads to
            // Welcome.
            onBack: () => router.canPop()
                ? router.pop()
                : router.go(AppRoutes.welcomePath),
            onContinue: () => unawaited(
              router.push(
                Uri(
                  path: AppRoutes.signUpPath,
                  queryParameters: {
                    AppRoutes.stepQuery: '${SignUpPage.onboardingSteps}',
                  },
                ).toString(),
              ),
            ),
          );
        },
      ),
      GoRoute(
        name: AppRoutes.signUp,
        path: AppRoutes.signUpPath,
        builder: (context, state) =>
            endsOnboarding(_signUp(context, state, dev)),
      ),
      GoRoute(
        name: AppRoutes.accountCreated,
        path: AppRoutes.accountCreatedPath,
        builder: (_, _) => const AccountCreatedPage(),
      ),
      GoRoute(
        name: AppRoutes.signIn,
        path: AppRoutes.signInPath,
        builder: (context, state) =>
            endsOnboarding(_signIn(context, state, dev, handoff)),
      ),
      RecoveryRoutes.publicFlow(handoff: handoff),
    ];
  }

  /// Sign in, with its form cubit and a connectivity watcher for the
  /// offline banner, both scoped to the route.
  ///
  /// The banner and the email prefill come from the session state, never
  /// from the URL, which must not carry an email (contracts/auth-routing.md).
  /// They are read when the form is made, which [SignInNoticeRefresh] does
  /// again when a notice arrives while Sign in is open below a flow.
  static Widget _signIn(
    BuildContext context,
    GoRouterState state,
    DevRoutes? dev,
    RecoveryEmailHandoff recoveryEmail,
  ) {
    final authBloc = context.read<AuthBloc>();
    final expiredQuery =
        state.uri.queryParameters[AppRoutes.reasonQuery] ==
        AppRoutes.reasonExpired;
    final from = state.uri.queryParameters[AppRoutes.fromQuery];
    final router = GoRouter.of(context);
    return SignInNoticeRefresh(
      child: MultiBlocProvider(
        providers: [
          // The getIt call sites of this route (CLAUDE.md §4).
          BlocProvider<SignInCubit>(
            create: (_) {
              final (banner, prefillEmail) = _noticeOf(
                authBloc.state,
                expiredQuery: expiredQuery,
              );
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
          BlocProvider<ConnectivityCubit>(
            create: (_) => sl<ConnectivityCubit>(),
          ),
          BlocProvider<SocialSignInCubit>(
            create: (_) => sl<SocialSignInCubit>(),
          ),
        ],
        child: AuthScreenExit(
          child: SignInPage(
            isRoot: !router.canPop(),
            onBack: router.pop,
            // The typed email goes through the hand-off, never the location
            // (spec 004 contracts/recovery-routing.md §2).
            onForgotPassword: (email) {
              recoveryEmail.put(email);
              unawaited(
                router.push(
                  AppRoutes.withFrom(AppRoutes.forgotPasswordPath, from),
                ),
              );
            },
            // Replaced, not pushed, so going back and forth doesn't stack up;
            // the return location goes along.
            onCreateAccount: () => router.pushReplacement(
              AppRoutes.withFrom(AppRoutes.signUpPath, from),
            ),
            onContinueAsGuest: () => _continueAsGuest(authBloc, router),
            onSocialPending: _openPending(router, from),
            returnTo: from,
            devEntry: dev?.entry,
          ),
        ),
      ),
    );
  }

  /// Sign in's banner and email prefill for [session]. The session-expired
  /// banner also shows for an [expiredQuery] location.
  static (SignInBanner?, String?) _noticeOf(
    AuthState session, {
    required bool expiredQuery,
  }) => switch (session) {
    Unauthenticated(reason: UnauthReason.accountCreated, :final prefillEmail) =>
      (SignInBanner.accountCreated, prefillEmail),
    Unauthenticated(reason: UnauthReason.passwordReset, :final prefillEmail) =>
      (SignInBanner.passwordUpdated, prefillEmail),
    Unauthenticated(reason: UnauthReason.expired) => (
      SignInBanner.expired,
      null,
    ),
    _ => (expiredQuery ? SignInBanner.expired : null, null),
  };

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
        BlocProvider<SocialSignInCubit>(create: (_) => sl<SocialSignInCubit>()),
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
          onSocialPending: _openPending(router, from),
          returnTo: from,
          step: step,
          devEntry: dev?.entry,
        ),
      ),
    );
  }

  /// Opens the screen a Google or Apple sign-in needs next ("Complete your
  /// account", "Link account"), keeping the guest's return location
  /// (contracts/ui-routes.md). The pending sign-in itself is in memory, so
  /// only `from` travels in the location.
  ///
  /// The push is not awaited: those screens replace one another, and a
  /// replaced push never completes.
  static void Function(SocialPendingStep step) _openPending(
    GoRouter router,
    String? from,
  ) => (step) {
    final path = switch (step) {
      SocialPendingStep.completeAccount => AppRoutes.completeAccountPath,
      SocialPendingStep.linkAccount => AppRoutes.linkAccountPath,
    };
    unawaited(router.push<void>(AppRoutes.withFrom(path, from)));
  };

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
