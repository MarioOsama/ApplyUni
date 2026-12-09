import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// A "coming soon" screen standing in for a route whose story isn't built
/// yet (spec 009 T023): a back bar with the screen's [title] over the same
/// blush empty state the tab placeholders use.
///
/// Each story swaps its route's builder for the real page, so this widget
/// goes away when the last one does.
class RoutePlaceholderPage extends StatelessWidget {
  /// Creates the placeholder titled [title].
  const RoutePlaceholderPage({required this.title, super.key});

  /// The screen's title, already localized.
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      navBar: AppAppBar.back(title: title, onBack: () => _back(context)),
      body: AppEmptyState(
        icon: AppIcons.cog,
        title: l10n.placeholderComingSoon,
        body: title,
      ),
    );
  }

  // Back pops, or goes home when the screen was opened from a link and
  // there is nothing below it.
  void _back(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.homePath);
    }
  }
}
