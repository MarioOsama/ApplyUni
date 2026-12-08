import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// G.6: `/notifications` for a guest (spec 005 US8, FR-031;
/// contracts/catalogue-routing.md §5), on the root navigator over the tabs.
/// The bell on Explore opens it.
///
/// It says why an account helps, with "Sign in" and "Create an account",
/// which push their screen with `/notifications` as the return location.
/// Signing in comes back here, where the route then builds the student's
/// list (spec 008) in place of this page. A signed-in student never sees
/// it.
///
/// The bar's back pops, or opens Explore when the page is the first one
/// (a cold start at this location). The bar is the frames' centred-title
/// one (`AppAppBar.modal`), as on P.1's not-found and error states.
class NotificationsGuestPage extends StatelessWidget {
  /// Creates the page.
  const NotificationsGuestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final router = GoRouter.of(context);
    void open(String path) => unawaited(
      router.push(AppRoutes.withFrom(path, AppRoutes.notificationsPath)),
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
        child: AppEmptyState(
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
