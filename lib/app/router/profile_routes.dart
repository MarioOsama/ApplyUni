import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/route_placeholder_page.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/confirm_identity_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/delete_account_page.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_details_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Spec 009's screens outside the tab roots: Profile details, Connected
/// accounts, Delete account and its identity step, and Contact us
/// (contracts/ui-routes.md).
///
/// They are top level, on the root navigator, so they cover the tab bar.
/// `accessOf` makes `/profile/…` account-only and `/contact` open to guests.
/// Profile details (US5) and Delete account with its identity step (US4)
/// are built; the others build a [RoutePlaceholderPage] until their story
/// replaces it.
abstract final class ProfileRoutes {
  /// The top-level routes.
  static List<RouteBase> rootRoutes() => [
    GoRoute(
      name: AppRoutes.profileDetails,
      path: AppRoutes.profileDetailsPath,
      // View only, from what the phone keeps: its own cubit, which reads the
      // details at once and makes no request (spec 009 US5).
      builder: (_, _) => BlocProvider<ProfileCubit>(
        create: (_) {
          final cubit = sl<ProfileCubit>();
          unawaited(cubit.load());
          return cubit;
        },
        child: Builder(
          builder: (context) => ProfileDetailsPage(
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(AppRoutes.profilePath),
            onContact: () =>
                unawaited(context.push<void>(AppRoutes.contactPath)),
          ),
        ),
      ),
    ),
    GoRoute(
      name: AppRoutes.connectedAccounts,
      path: AppRoutes.connectedAccountsPath,
      builder: (context, _) =>
          RoutePlaceholderPage(title: context.l10n.connectedTitle),
    ),
    GoRoute(
      name: AppRoutes.deleteAccount,
      path: AppRoutes.deleteAccountPath,
      builder: _deleteAccount,
    ),
    GoRoute(
      name: AppRoutes.deleteAccountConfirm,
      path: AppRoutes.deleteAccountConfirmPath,
      builder: _confirmIdentity,
    ),
    GoRoute(
      name: AppRoutes.contact,
      path: AppRoutes.contactPath,
      builder: (context, _) =>
          RoutePlaceholderPage(title: context.l10n.contactTitle),
    ),
  ];

  /// AD.1 and AD.2 (spec 009 US4). Leaving returns to Profile, whether this
  /// was pushed from it or opened from a link.
  static Widget _deleteAccount(BuildContext context, GoRouterState _) {
    final router = GoRouter.of(context);
    return BlocProvider<ConnectivityCubit>(
      create: (_) => sl<ConnectivityCubit>(),
      child: DeleteAccountPage(
        onContinue: () =>
            unawaited(router.push(AppRoutes.deleteAccountConfirmPath)),
        onLeave: () =>
            router.canPop() ? router.pop() : router.go(AppRoutes.profilePath),
      ),
    );
  }

  /// AD.3 to AD.7 and AD.5b. Back returns to AD.1; Cancel leaves the flow
  /// for Profile, with nothing deleted. A deleted account goes to Welcome
  /// through `AuthBloc`'s guard, not from here.
  static Widget _confirmIdentity(BuildContext context, GoRouterState _) {
    final router = GoRouter.of(context);
    final email = context.read<AuthBloc>().state.student?.email ?? '';
    return MultiBlocProvider(
      providers: [
        // The getIt call sites of this route (CLAUDE.md §4).
        BlocProvider<DeleteAccountCubit>(
          create: (_) {
            final cubit = sl<DeleteAccountCubit>();
            unawaited(cubit.load());
            return cubit;
          },
        ),
        BlocProvider<ConnectivityCubit>(create: (_) => sl<ConnectivityCubit>()),
      ],
      child: ConfirmIdentityPage(
        email: email,
        onBack: () => router.canPop()
            ? router.pop()
            : router.go(AppRoutes.deleteAccountPath),
        onCancel: () => router.go(AppRoutes.profilePath),
      ),
    );
  }
}
