import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/app_banner.dart';
import 'package:flutter/material.dart';

/// "You're offline. Connect to delete your account." (spec 009, AD.9): the
/// navy offline bar with the deletion's own text, announced when it appears.
class DeleteAccountOfflineBanner extends StatelessWidget {
  /// Creates the banner.
  const DeleteAccountOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final message = context.l10n.deleteAccountOffline;
    return Semantics(
      liveRegion: true,
      label: message,
      // The label above is the announcement; the banner's own text would be
      // read a second time.
      child: ExcludeSemantics(child: AppBanner.offline(body: message)),
    );
  }
}
