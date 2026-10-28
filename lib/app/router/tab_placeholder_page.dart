import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/tab_message_page.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The "coming soon" root of a tab, until the tab's own spec replaces it
/// (FR-032): a large nav bar with the tab's name over a blush empty state,
/// laid out by [TabMessagePage].
///
/// It also keeps the "Dev tools" entry reachable (FR-038), built from
/// [devEntry], which only the dev build passes (`DevRoutes.entry`), so prod
/// never shows it. Spec 001's test error button moved to the signed-in
/// Profile page in spec 003 (research R16).
class TabPlaceholderPage extends StatelessWidget {
  /// Creates the placeholder for [tab].
  const TabPlaceholderPage({required this.tab, this.devEntry, super.key});

  /// The tab this page stands in for: its label, icon and body text.
  final AppTab tab;

  /// Builds the "Dev tools" entry shown below the empty state, or null for
  /// none (prod).
  final WidgetBuilder? devEntry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final devEntry = this.devEntry;

    return TabMessagePage(
      tab: tab,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The default blush tone: a placeholder, where nothing went wrong
          // (FR-026).
          AppEmptyState(
            icon: tab.icon,
            title: l10n.placeholderComingSoon,
            body: tab.placeholderBody(l10n),
          ),
          if (devEntry != null) ...[
            SizedBox(height: AppSpacing.sectionGap),
            devEntry(context),
          ],
        ],
      ),
    );
  }
}
