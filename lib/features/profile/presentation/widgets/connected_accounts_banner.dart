import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_state.dart';
import 'package:flutter/material.dart';

/// The bar at the top of Connected accounts: the navy offline one (ST.8), or
/// the Blush error one for the provider's account used elsewhere (ST.7) and
/// for any other failure.
///
/// It is announced when it appears. [notice] is the last one, for the
/// provider the student tried ([provider]); [offline] wins over it, because
/// Connect can't work offline.
class ConnectedAccountsBanner extends StatelessWidget {
  /// Creates the banner.
  const ConnectedAccountsBanner({
    required this.offline,
    required this.notice,
    required this.provider,
    super.key,
  });

  /// Whether the phone has no connection.
  final bool offline;

  /// The last notice, or null for none.
  final ConnectedAccountsNotice? notice;

  /// The provider the notice is about.
  final SocialProvider? provider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = this.provider ?? SocialProvider.google;
    final String message;
    final Widget banner;
    if (offline || notice == ConnectedAccountsNotice.offline) {
      message = l10n.connectedOffline;
      banner = AppBanner.offline(body: message);
    } else {
      message = switch (notice) {
        ConnectedAccountsNotice.linkedElsewhere =>
          provider == SocialProvider.apple
              ? l10n.socialLinkedElsewhereApple
              : l10n.socialLinkedElsewhereGoogle,
        _ => l10n.connectedFailed(provider.brandName),
      };
      banner = AppBanner.error(body: message);
    }
    return Semantics(
      liveRegion: true,
      label: message,
      // The label above is the announcement; the banner's own text would be
      // read a second time.
      child: ExcludeSemantics(child: banner),
    );
  }
}
