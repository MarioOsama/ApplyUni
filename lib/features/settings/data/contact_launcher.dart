import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/features/settings/domain/entities/contact_target.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/contact_launcher.dart';
import 'package:url_launcher/url_launcher.dart';

/// [ContactLauncher] over `url_launcher` (spec 009, research R12).
///
/// - WhatsApp: `https://wa.me/<digits>` in `externalNonBrowserApplication`,
///   so it opens only in an app that handles the link and never falls back to
///   a web page (CT.8 covers the missing app).
/// - Call: `tel:<number>`. Email: `mailto:<address>`. Both external.
///
/// It calls `launchUrl` only, never `canLaunchUrl`, so Android's `<queries>`
/// and iOS's `LSApplicationQueriesSchemes` are not needed to decide; the
/// answer of `launchUrl` is the check. Nothing is logged but the channel: the
/// numbers are public, the address is configured, and neither is kept.
class UrlContactLauncher implements ContactLauncher {
  /// Creates the launcher; [logger] gets a warning when the platform fails.
  const UrlContactLauncher({required AppLogger logger}) : _logger = logger;

  final AppLogger _logger;

  @override
  Future<bool> open(ContactTarget target) async {
    try {
      return await launchUrl(_uri(target), mode: _mode(target.channel));
    } on Object catch (e) {
      _logger.warning(
        'Opening ${target.channel.name} failed: ${e.runtimeType}',
      );
      rethrow;
    }
  }

  static Uri _uri(ContactTarget target) => switch (target.channel) {
    ContactChannel.whatsApp => Uri(
      scheme: 'https',
      host: 'wa.me',
      // wa.me wants the number as digits only, with no `+`.
      path: target.address.replaceAll(RegExp(r'\D'), ''),
    ),
    ContactChannel.call => Uri(scheme: 'tel', path: target.address),
    ContactChannel.email => Uri(scheme: 'mailto', path: target.address),
  };

  static LaunchMode _mode(ContactChannel channel) => switch (channel) {
    ContactChannel.whatsApp => LaunchMode.externalNonBrowserApplication,
    ContactChannel.call ||
    ContactChannel.email => LaunchMode.externalApplication,
  };
}
