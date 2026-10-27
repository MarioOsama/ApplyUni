import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Leaves Sign in or Create account when the session changes in a way the
/// guard can't act on (contracts/auth-routing.md, "Leaving an auth
/// screen").
///
/// The guard re-runs on the router's location, and redirecting to the
/// location already shown leaves a pushed screen on top. So:
///
/// - becoming a guest opens Explore. The guard lets a guest stay on the
///   auth screens (rule 5), so a prompt can open them;
/// - signing in goes to this screen's own location, so the guard applies
///   rule 3 to it and replaces the stack: back to the tab a guest prompt
///   pushed it from (FR-041), or wherever its `from` says. When that
///   location is the router's, the guard already has, and this changes
///   nothing;
/// - a new account is left to the guard: rule 2 moves to Account created,
///   a different location, which replaces the stack by itself.
class AuthScreenExit extends StatelessWidget {
  /// Watches the session above [child], an auth screen.
  const AuthScreenExit({required this.child, super.key});

  /// The auth screen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) => switch (current) {
        Guest() => previous is! Guest,
        Authenticated(:final isNewAccount) =>
          !isNewAccount && previous is! Authenticated,
        Unauthenticated() => false,
      },
      listener: (context, state) {
        final router = GoRouter.of(context);
        if (state is Guest) {
          router.go(AppRoutes.explorePath);
        } else {
          router.go(GoRouterState.of(context).uri.toString());
        }
      },
      child: child,
    );
  }
}
