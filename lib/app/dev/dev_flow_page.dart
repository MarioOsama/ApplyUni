import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The dev-only flow screen (US3 #6): a modal nav bar with close, and a
/// pinned primary action. Dev builds only (R11).
///
/// Its route sits on the root navigator, so the page covers the tab bar as
/// every real flow will; closing it returns to the tab it was opened from.
/// The labels are English because the screen is never user-facing (R15).
class DevFlowPage extends StatelessWidget {
  /// Creates the flow screen.
  const DevFlowPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      navBar: AppAppBar.modal(
        title: 'Flow test',
        close: true,
        // A null onBack would render close disabled (contract rule 3).
        onBack: () => _close(context),
      ),
      body: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.sectionGap,
        ),
        child: const AppEmptyState(
          icon: AppIcons.send,
          title: 'A flow covers the tab bar',
          body:
              'Close or Done returns to the tab this flow was opened from, '
              'with its history intact.',
        ),
      ),
      actionBar: AppActionBar.primary(
        label: 'Done',
        onPressed: () => _close(context),
      ),
    );
  }

  // Opened by a deep link (`/dev/flow`) there is nothing to pop, so close
  // goes home instead of failing; the in-app link pushes and pops.
  void _close(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.homePath);
    }
  }
}
