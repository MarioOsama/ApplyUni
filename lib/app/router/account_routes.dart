import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/change_password_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/change_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/recovery_step_guard.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The signed-in student's account screens (spec 004
/// contracts/recovery-routing.md): top level, on the root navigator, so
/// they cover the tab bar.
///
/// Their paths are in no access table, so they are account-only: the
/// guard sends a guest or a signed-out student to Sign in, with `from`
/// (FR-020). The reset for the student's own account (FR-027) has a
/// [ShellRoute] of its own, like the public flow's, so its steps share one
/// bloc; `isValidReturnPath` keeps its paths out of `from`.
abstract final class AccountRoutes {
  /// The routes.
  static List<RouteBase> routes() => [
    GoRoute(
      name: AppRoutes.changePassword,
      path: AppRoutes.changePasswordPath,
      builder: _changePassword,
    ),
    ShellRoute(
      builder: (context, _, child) => MultiBlocProvider(
        providers: [
          // The getIt call sites of this flow (CLAUDE.md §4). The email is
          // the signed-in account's, read once as the flow starts.
          BlocProvider<PasswordRecoveryBloc>(
            create: (_) => sl<PasswordRecoveryBloc>(
              param1: RecoveryMode.ownAccount,
              param2: context.read<AuthBloc>().state.student?.email,
            ),
          ),
          BlocProvider<ConnectivityCubit>(
            create: (_) => sl<ConnectivityCubit>(),
          ),
        ],
        child: child,
      ),
      routes: [
        GoRoute(
          name: AppRoutes.changePasswordReset,
          path: AppRoutes.changePasswordResetPath,
          builder: _resetEmailStep,
          routes: [
            GoRoute(
              name: AppRoutes.changePasswordResetCode,
              path: _relative(AppRoutes.changePasswordResetCodePath),
              builder: _resetCodeStep,
            ),
            GoRoute(
              name: AppRoutes.changePasswordResetNew,
              path: _relative(AppRoutes.changePasswordResetNewPath),
              builder: _resetNewPasswordStep,
            ),
          ],
        ),
      ],
    ),
  ];

  /// A.15. Pushed from Profile, it pops with `true` once the password
  /// changed, and Profile shows the note. Opened from a link with nothing
  /// below it, it goes to Profile and shows the note itself.
  static Widget _changePassword(BuildContext context, GoRouterState _) {
    final router = GoRouter.of(context);
    return MultiBlocProvider(
      providers: [
        // The getIt call sites of this route (CLAUDE.md §4).
        BlocProvider<ChangePasswordCubit>(
          create: (_) {
            final cubit = sl<ChangePasswordCubit>();
            // A wait from earlier, even before a restart (FR-024a).
            unawaited(cubit.init());
            return cubit;
          },
        ),
        BlocProvider<ConnectivityCubit>(create: (_) => sl<ConnectivityCubit>()),
      ],
      child: Builder(
        builder: (context) => ChangePasswordPage(
          onDone: () {
            if (router.canPop()) {
              router.pop(true);
              return;
            }
            // The root messenger keeps the note through the `go`.
            showAppSnackbar(
              context,
              message: context.l10n.passwordUpdatedSnackbar,
            );
            router.go(AppRoutes.profilePath);
          },
          onBack: () =>
              router.canPop() ? router.pop() : router.go(AppRoutes.profilePath),
          onForgotCurrent: () =>
              unawaited(router.push(AppRoutes.changePasswordResetPath)),
        ),
      ),
    );
  }

  /// A.6 for the student's own email: not editable, and no "Remembered it?
  /// Sign in". Back returns to Change password.
  static Widget _resetEmailStep(BuildContext context, GoRouterState _) {
    final router = GoRouter.of(context);
    final bloc = context.read<PasswordRecoveryBloc>();
    return ForgotPasswordEmailPage(
      onCodeRequested: () =>
          unawaited(router.push(AppRoutes.changePasswordResetCodePath)),
      onBack: () {
        bloc.add(const PasswordRecoveryEvent.flowExited());
        router.canPop()
            ? router.pop()
            : router.go(AppRoutes.changePasswordPath);
      },
    );
  }

  /// A.7. Without a code sent in this run (a cold link), it goes to A.6
  /// (FR-028).
  static Widget _resetCodeStep(BuildContext context, GoRouterState _) {
    final router = GoRouter.of(context);
    return RecoveryStepGuard(
      step: RecoveryStep.code,
      onMissing: () => router.go(AppRoutes.changePasswordResetPath),
      child: VerifyOtpPage(
        onCodeAccepted: () =>
            unawaited(router.push(AppRoutes.changePasswordResetNewPath)),
        // A.6 is below: the page tells the bloc before this pops.
        onBack: router.pop,
      ),
    );
  }

  /// A.8. Without an accepted code (a cold link), it goes to A.6
  /// (FR-028).
  static Widget _resetNewPasswordStep(BuildContext context, GoRouterState _) {
    final router = GoRouter.of(context);
    final bloc = context.read<PasswordRecoveryBloc>();
    return RecoveryStepGuard(
      step: RecoveryStep.newPassword,
      onMissing: () => router.go(AppRoutes.changePasswordResetPath),
      child: ResetPasswordPage(
        // The repository already saved the new session, for the same
        // student, so AuthBloc is not told (recovery-routing §3); there is
        // no A.9. The step guard checked once, so the flow's end doesn't
        // move the student to step 1.
        onDone: () {
          bloc.add(const PasswordRecoveryEvent.flowExited());
          showAppSnackbar(
            context,
            message: context.l10n.passwordUpdatedSnackbar,
          );
          router.go(AppRoutes.profilePath);
        },
        // A.7 is below: the bloc is already back on the code step.
        onCodeRejected: router.pop,
        // A.7 is below: the page's pop callback tells the bloc.
        onBack: router.pop,
        // The sign-in after the reset failed and AuthBloc signed out. The
        // guard leaves this account-only path for Sign in, with no `from`
        // into the flow (recovery-routing §1); going there here too makes
        // it so whichever runs first.
        onSignIn: () => router.go(AppRoutes.signInPath),
      ),
    );
  }

  /// [path] relative to `/profile/change-password/reset`, as a nested
  /// route's path.
  static String _relative(String path) =>
      path.substring('${AppRoutes.changePasswordResetPath}/'.length);
}
