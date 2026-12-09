import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_screen_exit.dart';
import 'package:apply_uni_app/app/router/route_placeholder_page.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/pending_social_sign_in_store.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/complete_account_page.dart';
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
/// a student can't open one by typing its location. Link account and Link
/// your existing account are placeholders until their story.
abstract final class SocialFlowRoutes {
  /// The top-level routes. [pending] is the holder of the pending sign-in;
  /// without it the app's own is read when a location is opened.
  static List<RouteBase> rootRoutes({
    PendingSocialSignInStore Function()? pending,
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
        builder: (context, _) =>
            RoutePlaceholderPage(title: context.l10n.linkAccountTitle),
      ),
      GoRoute(
        name: AppRoutes.linkExisting,
        path: AppRoutes.linkExistingPath,
        builder: (context, _) =>
            RoutePlaceholderPage(title: context.l10n.linkExistingTitle),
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
}
