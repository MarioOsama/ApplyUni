import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_screen_exit.dart';
import 'package:apply_uni_app/app/router/recovery_email_handoff.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/pending_social_sign_in_store.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_existing_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/complete_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_existing_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// The three in-flow screens of Google and Apple sign-in (spec 009
/// contracts/ui-routes.md): Complete your account, "You already have an
/// account" and "Link your existing account".
///
/// Top level, on the root navigator, beside Account created. `accessOf`
/// makes them public and `isValidReturnPath` refuses them as a return path.
/// Each needs the pending sign-in that the sign-in screens leave in memory
/// and redirects to Sign in without it (a cold start, a deep link, an expiry):
/// a student can't open one by typing its location. The two link screens need
/// a pending sign-in that is waiting to be linked.
///
/// The screens replace one another with `pushReplacement`, and go_router never
/// completes the push of a replaced screen. So whoever opens one of them must
/// not wait on that push.
abstract final class SocialFlowRoutes {
  /// The top-level routes. [pending] is the holder of the pending sign-in;
  /// without it the app's own is read when a location is opened.
  ///
  /// [recoveryEmail] is the hand-off the password reset takes the email from
  /// (the router's one, shared with Sign in); without it "Forgot password?"
  /// opens the reset with no email filled in.
  static List<RouteBase> rootRoutes({
    PendingSocialSignInStore Function()? pending,
    RecoveryEmailHandoff? recoveryEmail,
  }) {
    PendingSocialSignInStore store() =>
        pending == null ? sl<PendingSocialSignInStore>() : pending();
    return [
      GoRoute(
        name: AppRoutes.completeAccount,
        path: AppRoutes.completeAccountPath,
        redirect: (_, state) => store().peek()?.outcome is PendingNeedsAccount
            ? null
            : AppRoutes.signInPath,
        builder: _completeAccount,
      ),
      GoRoute(
        name: AppRoutes.linkAccount,
        path: AppRoutes.linkAccountPath,
        redirect: (_, _) => store().peek()?.outcome is PendingNeedsLink
            ? null
            : AppRoutes.signInPath,
        builder: (context, state) => _link(
          context,
          state,
          existing: false,
          recoveryEmail: recoveryEmail,
        ),
      ),
      GoRoute(
        name: AppRoutes.linkExisting,
        path: AppRoutes.linkExistingPath,
        redirect: (_, _) => store().peek()?.outcome is PendingNeedsLink
            ? null
            : AppRoutes.signInPath,
        builder: (context, state) =>
            _link(context, state, existing: true, recoveryEmail: recoveryEmail),
      ),
    ];
  }

  /// Complete your account, with its form cubit and a connectivity watcher
  /// for the offline bar, both scoped to the route.
  ///
  /// The guest's `from` travels in the location, since the pending sign-in
  /// holds the token only: the link steps that replace this screen carry it
  /// on, and an [AuthScreenExit] applies the guard's rules to this
  /// location once the session changes in a way it can't act on (a student
  /// who turned out to have an account).
  static Widget _completeAccount(BuildContext context, GoRouterState state) {
    final from = state.uri.queryParameters[AppRoutes.fromQuery];
    final router = GoRouter.of(context);
    return MultiBlocProvider(
      providers: [
        // The getIt call sites of this route (CLAUDE.md §4).
        BlocProvider<CompleteAccountCubit>(
          create: (_) {
            final cubit = sl<CompleteAccountCubit>();
            unawaited(cubit.init());
            return cubit;
          },
        ),
        BlocProvider<ConnectivityCubit>(create: (_) => sl<ConnectivityCubit>()),
      ],
      child: AuthScreenExit(
        child: CompleteAccountPage(
          // Opened by a push, so back returns to the screen it came from;
          // with nothing below it (a restored stack) Sign in opens.
          onClose: () =>
              router.canPop() ? router.pop() : router.go(AppRoutes.signInPath),
          onLink: () => unawaited(
            router.pushReplacement(
              AppRoutes.withFrom(AppRoutes.linkAccountPath, from),
            ),
          ),
          onLinkExisting: () => unawaited(
            router.pushReplacement(
              AppRoutes.withFrom(AppRoutes.linkExistingPath, from),
            ),
          ),
          openLink: (url) => launchUrl(url, mode: LaunchMode.inAppBrowserView),
        ),
      ),
    );
  }

  /// Link account (A.19, A.20) or, for [existing], Link your existing
  /// account (A.23), with its form cubit and a connectivity watcher, both
  /// scoped to the route.
  ///
  /// The guest's `from` travels in the location and goes on to the screens
  /// that replace this one. "Forgot password?" drops the pending sign-in
  /// first, so the reset replaces this screen: once the password is reset the
  /// student is signed in with it and continues with the provider again to
  /// link (spec 009 US3 #5). The email reaches the reset through the
  /// [RecoveryEmailHandoff], never the location.
  static Widget _link(
    BuildContext context,
    GoRouterState state, {
    required bool existing,
    required RecoveryEmailHandoff? recoveryEmail,
  }) {
    final from = state.uri.queryParameters[AppRoutes.fromQuery];
    final router = GoRouter.of(context);
    // Opened by a push, so back returns to the screen it came from; with
    // nothing below it (a restored stack) Sign in opens.
    void close() =>
        router.canPop() ? router.pop() : router.go(AppRoutes.signInPath);
    void forgotPassword(String email) {
      recoveryEmail?.put(email);
      unawaited(
        router.pushReplacement(
          AppRoutes.withFrom(AppRoutes.forgotPasswordPath, from),
        ),
      );
    }

    void completeAccount() => unawaited(
      router.pushReplacement(
        AppRoutes.withFrom(AppRoutes.completeAccountPath, from),
      ),
    );

    return MultiBlocProvider(
      providers: [
        // The getIt call sites of this route (CLAUDE.md §4).
        if (existing)
          BlocProvider<LinkExistingCubit>(
            create: (_) {
              final cubit = sl<LinkExistingCubit>();
              unawaited(cubit.init());
              return cubit;
            },
          )
        else
          BlocProvider<LinkAccountCubit>(
            create: (_) {
              final cubit = sl<LinkAccountCubit>();
              unawaited(cubit.init());
              return cubit;
            },
          ),
        BlocProvider<ConnectivityCubit>(create: (_) => sl<ConnectivityCubit>()),
      ],
      child: AuthScreenExit(
        child: existing
            ? LinkExistingPage(
                onClose: close,
                onForgotPassword: forgotPassword,
                onCompleteAccount: completeAccount,
              )
            : LinkAccountPage(
                onClose: close,
                onForgotPassword: forgotPassword,
                onCompleteAccount: completeAccount,
              ),
      ),
    );
  }
}
