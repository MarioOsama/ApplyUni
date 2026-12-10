import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/reach_us_actions.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/confirm_identity_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/delete_account_page.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_cubit.dart';
import 'package:apply_uni_app/features/contact/presentation/pages/contact_page.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/connected_accounts_page.dart';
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
/// Profile details (US5), Delete account with its identity step (US4) and
/// Contact us (US7) and Connected accounts (US9) are built.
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
      builder: _connectedAccounts,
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
      builder: _contact,
    ),
  ];

  /// Connected accounts (ST.4 to ST.8, spec 009 US9). Its cubit reads the
  /// rows from the phone and runs Connect; the page opens the password sheet
  /// over itself.
  static Widget _connectedAccounts(BuildContext context, GoRouterState _) {
    final router = GoRouter.of(context);
    final student = context.read<AuthBloc>().state.student ?? Student.empty;
    return MultiBlocProvider(
      providers: [
        BlocProvider<ConnectedAccountsCubit>(
          create: (_) {
            final cubit = sl<ConnectedAccountsCubit>();
            unawaited(cubit.load());
            return cubit;
          },
        ),
        BlocProvider<ConnectivityCubit>(create: (_) => sl<ConnectivityCubit>()),
      ],
      child: ConnectedAccountsPage(
        student: student,
        onBack: () =>
            router.canPop() ? router.pop() : router.go(AppRoutes.profilePath),
      ),
    );
  }

  /// Contact us (CT.1 to CT.9). A guest's text is still there when Sign in
  /// returns here (FR-052a): while Sign in is only open over the form its
  /// cubit is the same one, and a new session tells it so (it leaves CT.9);
  /// when signing in replaces the stack, the form is built again and takes
  /// the text the old one kept in the draft store.
  ///
  /// Sign in and Create an account are pushed with this page as the place to
  /// return to. "Or reach us directly" isn't passed yet: it appears when
  /// the reach-us story (US8) gives the page its three actions.
  static Widget _contact(BuildContext context, GoRouterState _) {
    final router = GoRouter.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider<ContactCubit>(
          create: (_) {
            final cubit = sl<ContactCubit>();
            unawaited(cubit.init());
            return cubit;
          },
        ),
        BlocProvider<ConnectivityCubit>(create: (_) => sl<ConnectivityCubit>()),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            !previous.isSignedIn && current.isSignedIn,
        listener: (context, _) =>
            unawaited(context.read<ContactCubit>().sessionStarted()),
        child: Builder(
          builder: (context) {
            final cubit = context.read<ContactCubit>();
            final auth = context.read<AuthBloc>();
            Future<void> openToReturn(String path) async {
              cubit.keepForSignIn();
              await router.push<void>(
                AppRoutes.withFrom(path, AppRoutes.contactPath),
              );
              // Back with no session: this form still has the text.
              if (!auth.state.isSignedIn) cubit.discardKept();
            }

            return ContactPage(
              onClose: () => router.canPop()
                  ? router.pop()
                  : router.go(AppRoutes.profilePath),
              onSignIn: () => unawaited(openToReturn(AppRoutes.signInPath)),
              onCreateAccount: () =>
                  unawaited(openToReturn(AppRoutes.signUpPath)),
              onWhatsApp: () => unawaited(ReachUs.whatsApp(context)),
              onCall: () => unawaited(ReachUs.call(context)),
              onEmail: () => unawaited(ReachUs.email(context)),
            );
          },
        ),
      ),
    );
  }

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
