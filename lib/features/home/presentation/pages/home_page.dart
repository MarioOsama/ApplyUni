import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/app_scaffold.dart';
import 'package:apply_uni_app/core/widgets/offline_banner.dart';
import 'package:apply_uni_app/features/home/presentation/widgets/dev_language_switch.dart';
import 'package:apply_uni_app/features/home/presentation/widgets/test_error_button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The placeholder home screen: it confirms that the app foundation works.
///
/// In the dev flavor it also shows [DevLanguageSwitch]; in debug builds of
/// the prod flavor, [TestErrorButton]. An [OfflineBanner] sits above the
/// content while the device is offline; it reads the `ConnectivityCubit`
/// that the home route provides, so this widget never creates one.
class HomePage extends StatelessWidget {
  /// Creates a [HomePage] for the running [flavor].
  ///
  /// [isRelease] defaults to [kReleaseMode]; tests pass it to cover both
  /// build modes.
  const HomePage({
    required this.flavor,
    required this.errorReporter,
    this.isRelease = kReleaseMode,
    super.key,
  });

  /// The running flavor, passed in by the route builder so this widget
  /// never reads the service locator.
  final Flavor flavor;

  /// Where [TestErrorButton] sends its fake errors.
  final ErrorReporter errorReporter;

  /// Whether this is a release build.
  final bool isRelease;

  // Only prod sends to Sentry, so only there is the button useful; release
  // builds never show it, so it never reaches the stores.
  bool get _showsTestErrorButton => flavor == Flavor.prod && !isRelease;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppScaffold(
      top: const OfflineBanner(),
      appBar: AppBar(title: Text(l10n.homeTitle)),
      // Scrollable so large text scales never overflow on small screens.
      body: ListView(
        padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s24),
        children: [
          Text(
            l10n.homeFoundationReady,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (flavor == Flavor.dev) ...[
            SizedBox(height: AppSpacing.s24),
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: DevLanguageSwitch(),
            ),
          ],
          if (_showsTestErrorButton) ...[
            SizedBox(height: AppSpacing.s24),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TestErrorButton(reporter: errorReporter),
            ),
          ],
        ],
      ),
    );
  }
}
