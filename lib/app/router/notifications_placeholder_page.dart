import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// `/notifications` until spec 010 builds the list (spec 005 US8, FR-031;
/// contracts/catalogue-routing.md §5), on the root navigator over the
/// tabs. The bell on Explore opens it.
///
/// - A guest gets G.6: why an account helps, with "Sign in" and "Create an
///   account", which push their screen with `/notifications` as the return
///   location. Signing in comes back here, to N.1.
/// - A signed-in student gets N.1: notifications are on their way, and
///   "Back to Explore". There is no list and nothing unread.
///
/// The bar's back pops, or opens Explore when the page is the first one
/// (a cold start at this location). The bar is the frames' centred-title
/// one (`AppAppBar.modal`), as on P.1's not-found and error states.
class NotificationsPlaceholderPage extends StatelessWidget {
  /// Creates the page.
  const NotificationsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final router = GoRouter.of(context);
    void open(String path) => unawaited(
      router.push(AppRoutes.withFrom(path, AppRoutes.notificationsPath)),
    );
    final isSignedIn = context.select<AuthBloc, bool>(
      (bloc) => bloc.state.isSignedIn,
    );

    return AppScaffold(
      navBar: AppAppBar.modal(
        title: l10n.notificationsLabel,
        onBack: () => _back(router),
      ),
      body: Padding(
        // At the top of the body, as the catalogue's full-screen states.
        padding: EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.sectionGap,
        ),
        child: isSignedIn
            ? AppEmptyState(
                icon: AppIcons.bell,
                title: l10n.notificationsSoonTitle,
                body: l10n.notificationsSoonBody,
                primaryLabel: l10n.catalogueBackToExplore,
                onPrimary: () => router.go(AppRoutes.explorePath),
              )
            : AppEmptyState(
                icon: AppIcons.bell,
                title: l10n.guestNotificationsTitle,
                body: l10n.guestNotificationsBody,
                primaryLabel: l10n.guestPromptSignIn,
                onPrimary: () => open(AppRoutes.signInPath),
                secondaryLabel: l10n.accountPromptCreateAccount,
                onSecondary: () => open(AppRoutes.signUpPath),
              ),
      ),
    );
  }

  static void _back(GoRouter router) {
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.explorePath);
    }
  }
}
