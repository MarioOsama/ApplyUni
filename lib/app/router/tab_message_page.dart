import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// A tab root that shows one message instead of content: a large nav bar
/// with the tab's name and an optional [subtitle], the [OfflineBanner], and
/// [child] below, scrolling when it doesn't fit (a large text scale).
///
/// The "coming soon" placeholder centres [child] in the body. The guest
/// prompts (G.4, G.5) pass [atTop]: their frames place the message at the
/// top of the body, a section gap under the bar, as the catalogue's
/// full-screen states do. The [OfflineBanner] reads the
/// `ConnectivityCubit` the shell route provides, so this widget never
/// creates one.
class TabMessagePage extends StatelessWidget {
  /// Creates the page of [tab], showing [child].
  const TabMessagePage({
    required this.tab,
    required this.child,
    this.subtitle,
    this.atTop = false,
    super.key,
  });

  /// The tab, for the nav bar's title.
  final AppTab tab;

  /// The line under the title ("Your shortlist"), or null for none.
  final String? subtitle;

  /// Whether [child] sits at the top of the body instead of its centre.
  final bool atTop;

  /// The message, usually an `AppEmptyState`.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final navBar = AppAppBar.large(
      title: tab.label(context.l10n),
      subtitle: subtitle,
    );
    final padded = Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sectionGap),
      child: child,
    );
    if (atTop) {
      return AppScaffold(
        navBar: navBar,
        top: const OfflineBanner(),
        body: padded,
      );
    }
    return AppScaffold(
      navBar: navBar,
      top: const OfflineBanner(),
      // The body scrolls by itself (see LayoutBuilder below).
      scrollable: false,
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          // At least the visible height, so the content is centred when it
          // fits and scrolls instead of overflowing at large text scales.
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: padded),
          ),
        ),
      ),
    );
  }
}
