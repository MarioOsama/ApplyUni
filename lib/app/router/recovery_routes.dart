import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/recovery_email_handoff.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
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
  /// `/forgot-password`, A.7 at `/forgot-password/code`, and [steps]
  /// nested under A.6 beside it.
  ///
  /// [steps] are the later steps' routes, their paths relative to
  /// `/forgot-password`. Until A.8 and A.9 are built (T033, T034) there
  /// are none, and tests pass stand-ins.
  static RouteBase publicFlow({
    required RecoveryEmailHandoff handoff,
    List<RouteBase> steps = const [],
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
          ...steps,
        ],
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

  /// [path] relative to `/forgot-password`, as a nested route's path.
  static String _relative(String path) =>
      path.substring('${AppRoutes.forgotPasswordPath}/'.length);
}
