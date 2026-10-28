import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// A tab root that shows one message instead of content: a large nav bar
/// with the tab's name, the [OfflineBanner], and [child] centred below,
/// scrolling when it doesn't fit (a large text scale).
///
/// The "coming soon" placeholder and the guest prompt both use it. The
/// [OfflineBanner] reads the `ConnectivityCubit` the shell route provides,
/// so this widget never creates one.
class TabMessagePage extends StatelessWidget {
  /// Creates the page of [tab], showing [child].
  const TabMessagePage({required this.tab, required this.child, super.key});

  /// The tab, for the nav bar's title.
  final AppTab tab;

  /// The message, usually an `AppEmptyState`.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      navBar: AppAppBar.large(title: tab.label(context.l10n)),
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
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
