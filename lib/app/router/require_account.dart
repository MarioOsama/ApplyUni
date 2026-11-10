import 'dart:async';

import 'package:apply_uni_app/app/router/account_prompt.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Asks for an account at the moment of an action that needs one
/// (005 FR-026, replacing 003 FR-043's direct push to Sign in;
/// specs/005-university-discovery/contracts/catalogue-routing.md §3).
///
/// Signed in: returns true and does nothing else.
/// Guest: shows the account sheet with [prompt] and returns false once it
/// closes.
///  - "Sign in" pushes Sign in, and "Create an account" pushes Create
///    account, both with [returnTo] as `from`;
///  - "Stay as a guest", a swipe down or a tap outside closes the sheet.
///
/// [returnTo] is the location of the action's result, not necessarily the
/// current one. For Apply it is the Apply location, so signing in lands on
/// P.6 with P.1 under it (005 FR-027). It must be a path of this app; one
/// the guard can't return to opens Explore instead. Nothing is stored.
///
/// ```dart
/// if (!await requireAccount(context, returnTo: location, prompt: prompt)) {
///   return;
/// }
/// // Save, apply…
/// ```
///
/// Features call this rather than reading `AuthBloc` themselves
/// (CLAUDE.md §4, contracts/auth-routing.md).
Future<bool> requireAccount(
  BuildContext context, {
  required String returnTo,
  required AccountPrompt prompt,
}) async {
  if (context.read<AuthBloc>().state.isSignedIn) return true;
  final router = GoRouter.of(context);
  final l10n = context.l10n;
  final choice = await showAppAccountPromptSheet(
    context,
    title: prompt.title,
    message: prompt.message,
    signInLabel: l10n.guestPromptSignIn,
    createAccountLabel: l10n.accountPromptCreateAccount,
    stayLabel: l10n.accountPromptStay,
    closeLabel: l10n.actionClose,
  );
  final path = switch (choice) {
    AccountPromptChoice.signIn => AppRoutes.signInPath,
    AccountPromptChoice.createAccount => AppRoutes.signUpPath,
    null => null,
  };
  if (path != null) unawaited(router.push(AppRoutes.withFrom(path, returnTo)));
  return false;
}
