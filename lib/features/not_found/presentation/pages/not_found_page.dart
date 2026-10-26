import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The screen for a location with no route, such as an outdated deep link
/// or a dev-only path in prod.
///
/// The router shows it from its error builder: a back nav bar over a
/// neutral empty state (R17), whose "Go home" button goes to home.
///
/// The back control pops when there is a page to return to (the not-found
/// page was pushed on top of one) and otherwise goes home too. The usual
/// way here is a deep link, which leaves nothing to pop, and a back
/// control that did nothing would read as broken.
class NotFoundPage extends StatelessWidget {
  /// Creates a [NotFoundPage].
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppScaffold(
      navBar: AppAppBar.back(
        title: l10n.notFoundTitle,
        onBack: () => _back(context),
      ),
      // The body scrolls by itself (see LayoutBuilder below).
      scrollable: false,
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          // At least the visible height, so the message is centred when it
          // fits and scrolls instead of overflowing at large text scales.
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  vertical: AppSpacing.sectionGap,
                ),
                // Neutral: something went wrong, where the brand blush
                // would read as a warning (FR-026).
                child: AppEmptyState(
                  icon: AppIcons.searchX,
                  title: l10n.notFoundTitle,
                  body: l10n.notFoundMessage,
                  primaryLabel: l10n.goHome,
                  onPrimary: () => context.go(AppRoutes.homePath),
                  tone: AppEmptyTone.neutral,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _back(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.homePath);
    }
  }
}
