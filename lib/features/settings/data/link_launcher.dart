import 'package:apply_uni_app/features/settings/domain/entities/link_target.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/link_launcher.dart';
import 'package:url_launcher/url_launcher.dart';

/// [LinkLauncher] over `url_launcher` (spec 009, research R14).
///
/// In-app pages use the in-app browser, like 003's consent links; the store
/// page opens externally, in the store app where there is one. It calls
/// `launchUrl` only, so no `<queries>` entry is needed: its answer is the
/// check.
class UrlLinkLauncher implements LinkLauncher {
  /// Creates the launcher.
  const UrlLinkLauncher();

  @override
  Future<bool> open(LinkTarget target) => launchUrl(
    target.url,
    mode: target.inApp
        ? LaunchMode.inAppBrowserView
        : LaunchMode.externalApplication,
  );
}
