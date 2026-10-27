import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The "coming soon" root of a tab, until the tab's own spec replaces it
/// (FR-032): a large nav bar with the tab's name over a blush empty state.
///
/// It also keeps the "Dev tools" entry reachable (FR-038), built from
/// [devEntry], which only the dev build passes (`DevRoutes.entry`), so prod
/// never shows it. Spec 001's test error button moved to the signed-in
/// Profile page in spec 003 (research R16).
///
/// An [OfflineBanner] sits above the content while the device is offline.
/// It reads the `ConnectivityCubit` that the shell route provides, so this
/// widget never creates one.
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

    return AppScaffold(
      navBar: AppAppBar.large(title: tab.label(l10n)),
      top: const OfflineBanner(),
      // The body scrolls by itself (see LayoutBuilder below).
      scrollable: false,
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          // At least the visible height, so the content is centred when it
          // fits and scrolls instead of overflowing at large text scales.
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  vertical: AppSpacing.sectionGap,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // The default blush tone: a placeholder, where nothing
                    // went wrong (FR-026).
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
