import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Asks for an account at the moment of an action that needs one (FR-043),
/// such as saving a programme (spec 005) or applying (spec 006).
///
/// Signed in, it returns `true` and does nothing else: go ahead. Otherwise
/// (a guest) it pushes Sign in with [returnTo] as the return location and
/// returns `false`: don't. Back returns to the screen as it was; once
/// signed in, `AuthScreenExit` and the guard open [returnTo]. It must be a
/// path of this app, usually the current location
/// (`GoRouterState.of(context).uri.toString()`); one the guard can't
/// return to opens Explore instead.
///
/// ```dart
/// if (!await requireAccount(context, returnTo: location)) return;
/// // Save, apply…
/// ```
///
/// Later features call this rather than reading `AuthBloc` themselves
/// (CLAUDE.md §4, contracts/auth-routing.md).
Future<bool> requireAccount(
  BuildContext context, {
  required String returnTo,
}) async {
  if (context.read<AuthBloc>().state.isSignedIn) return true;
  unawaited(
    GoRouter.of(
      context,
    ).push(AppRoutes.withFrom(AppRoutes.signInPath, returnTo)),
  );
  return false;
}
