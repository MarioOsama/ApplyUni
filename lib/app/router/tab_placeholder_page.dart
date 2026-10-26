import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The "coming soon" root of a tab, until the tab's own spec replaces it
/// (FR-032): a large nav bar with the tab's name over a blush empty state.
///
/// It also keeps spec 001's tools reachable (FR-038):
///
/// - the "Dev tools" entry, built from [devEntry], which only the dev
///   build passes (`DevRoutes.entry`), so prod never shows it;
/// - [TestErrorButton], on the Profile tab of prod debug builds only.
///
/// An [OfflineBanner] sits above the content while the device is offline.
/// It reads the `ConnectivityCubit` that the shell route provides, so this
/// widget never creates one.
class TabPlaceholderPage extends StatelessWidget {
  /// Creates the placeholder for [tab] in the running [flavor].
  ///
  /// [isRelease] defaults to [kReleaseMode]; tests pass it to cover both
  /// build modes, since `flutter test` always runs in debug.
  const TabPlaceholderPage({
    required this.tab,
    required this.flavor,
    required this.errorReporter,
    this.devEntry,
    this.isRelease = kReleaseMode,
    super.key,
  });

  /// The tab this page stands in for: its label, icon and body text.
  final AppTab tab;

  /// The running flavor, passed in by the route builder so this widget
  /// never reads the service locator.
  final Flavor flavor;

  /// Where [TestErrorButton] sends its fake errors.
  final ErrorReporter errorReporter;

  /// Builds the "Dev tools" entry shown below the empty state, or null for
  /// none (prod).
  final WidgetBuilder? devEntry;

  /// Whether this is a release build.
  final bool isRelease;

  // Only prod sends to Sentry, so only there is the button useful; release
  // builds never show it, so it never reaches the stores. One tab is
  // enough, and Profile is where settings-like tools belong.
  bool get _showsTestErrorButton =>
      tab == AppTab.profile && flavor == Flavor.prod && !isRelease;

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
                    if (_showsTestErrorButton) ...[
                      SizedBox(height: AppSpacing.sectionGap),
                      TestErrorButton(reporter: errorReporter),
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
