import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/recovery_email_handoff.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/password_reset_success_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/recovery_step_guard.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The password-reset flow's routes (spec 004
/// contracts/recovery-routing.md).
///
/// Every step sits in one [ShellRoute] whose builder creates the flow's
/// [PasswordRecoveryBloc], so the steps share it and it closes, with all
/// it holds, when the shell leaves the stack (FR-029). Only `from`, a
/// path, travels in the locations; the email comes through the
/// [RecoveryEmailHandoff].
abstract final class RecoveryRoutes {
  /// The public flow, reached from Sign in without a session: A.6 at
  /// `/forgot-password`, with A.7 (`…/code`) and A.8 (`…/new-password`)
  /// pushed above it, and A.9 at `/forgot-password/done`.
  ///
  /// A.9 is the shell's own route, not A.6's: A.8 `go`es there, so the
  /// steps leave the history and A.9 is alone in it.
  static RouteBase publicFlow({
    required RecoveryEmailHandoff handoff,
  }) => ShellRoute(
    builder: (context, _, child) => MultiBlocProvider(
      providers: [
        // The getIt call sites of this flow (CLAUDE.md §4). The email Sign
        // in handed over is taken now, so a later visit starts empty.
        BlocProvider<PasswordRecoveryBloc>(
          create: (_) => sl<PasswordRecoveryBloc>(
            param1: RecoveryMode.public,
            param2: handoff.take(),
          ),
        ),
        BlocProvider<ConnectivityCubit>(create: (_) => sl<ConnectivityCubit>()),
      ],
      child: child,
    ),
    routes: [
      GoRoute(
        name: AppRoutes.forgotPassword,
        path: AppRoutes.forgotPasswordPath,
        builder: _emailStep,
        routes: [
          GoRoute(
            name: AppRoutes.forgotPasswordCode,
            path: _relative(AppRoutes.forgotPasswordCodePath),
            builder: _codeStep,
          ),
          GoRoute(
            name: AppRoutes.forgotPasswordNew,
            path: _relative(AppRoutes.forgotPasswordNewPath),
            builder: _newPasswordStep,
          ),
        ],
      ),
      GoRoute(
        name: AppRoutes.forgotPasswordDone,
        path: AppRoutes.forgotPasswordDonePath,
        builder: _doneStep,
      ),
    ],
  );

  /// A.6. Back and "Remembered it? Sign in" leave the flow: back to Sign
  /// in below, or to a new Sign in when the flow was opened from a link.
  static Widget _emailStep(BuildContext context, GoRouterState state) {
    final from = state.uri.queryParameters[AppRoutes.fromQuery];
    final router = GoRouter.of(context);
    final bloc = context.read<PasswordRecoveryBloc>();
    void leave() {
      bloc.add(const PasswordRecoveryEvent.flowExited());
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(AppRoutes.withFrom(AppRoutes.signInPath, from));
      }
    }

    return ForgotPasswordEmailPage(
      // `from` goes along so the flow can end where Sign in would have.
      onCodeRequested: () => unawaited(
        router.push(AppRoutes.withFrom(AppRoutes.forgotPasswordCodePath, from)),
      ),
      onBack: leave,
      onSignIn: leave,
    );
  }

  /// A.7. Without a code sent in this run (a cold link), it goes to A.6
  /// (FR-028).
  static Widget _codeStep(BuildContext context, GoRouterState state) {
    final from = state.uri.queryParameters[AppRoutes.fromQuery];
    final router = GoRouter.of(context);
    return RecoveryStepGuard(
      step: RecoveryStep.code,
      onMissing: () =>
          router.go(AppRoutes.withFrom(AppRoutes.forgotPasswordPath, from)),
      child: VerifyOtpPage(
        onCodeAccepted: () => unawaited(
          router.push(
            AppRoutes.withFrom(AppRoutes.forgotPasswordNewPath, from),
          ),
        ),
        // A.6 is below: the page tells the bloc before this pops.
        onBack: router.pop,
      ),
    );
  }

  /// A.8. Without an accepted code (a cold link), it goes to A.6
  /// (FR-028).
  static Widget _newPasswordStep(BuildContext context, GoRouterState state) {
    final from = state.uri.queryParameters[AppRoutes.fromQuery];
    final router = GoRouter.of(context);
    return RecoveryStepGuard(
      step: RecoveryStep.newPassword,
      onMissing: () =>
          router.go(AppRoutes.withFrom(AppRoutes.forgotPasswordPath, from)),
      child: ResetPasswordPage(
        // A `go`, so back can't return to the steps (FR-018).
        onDone: () => router.go(
          AppRoutes.withFrom(AppRoutes.forgotPasswordDonePath, from),
        ),
        // A.7 is below: the bloc is already back on the code step.
        onCodeRejected: router.pop,
        // A.7 is below: the page's pop callback tells the bloc.
        onBack: router.pop,
        // The page added FlowExited and told AuthBloc first. The guard
        // leaves a signed-out student on a public route, so the page asks
        // (recovery-routing §3).
        onSignIn: () =>
            router.go(AppRoutes.withFrom(AppRoutes.signInPath, from)),
      ),
    );
  }

  /// A.9. Without a session from this run (a cold link), it goes to A.6
  /// (FR-028). Continue hands the session to `AuthBloc`, and the guard
  /// leaves for `from` or Explore.
  static Widget _doneStep(BuildContext context, GoRouterState state) {
    final from = state.uri.queryParameters[AppRoutes.fromQuery];
    final router = GoRouter.of(context);
    return RecoveryStepGuard(
      step: RecoveryStep.done,
      onMissing: () =>
          router.go(AppRoutes.withFrom(AppRoutes.forgotPasswordPath, from)),
      child: const PasswordResetSuccessPage(),
    );
  }

  /// [path] relative to `/forgot-password`, as a nested route's path.
  static String _relative(String path) =>
      path.substring('${AppRoutes.forgotPasswordPath}/'.length);
}
