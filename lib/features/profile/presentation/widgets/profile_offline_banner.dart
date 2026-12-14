import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// "You're offline. Showing your saved details." (PR.7, FR-039): the navy
/// offline bar with Profile's own wording, since everything on the screen is
/// kept on the phone.
///
/// Announced when it appears, like the shell's `OfflineBanner`. The page
/// decides when to show it from `ProfileReady.offline`.
class ProfileOfflineBanner extends StatelessWidget {
  /// Creates the banner.
  const ProfileOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final message = context.l10n.profileOfflineBanner;
    return Semantics(
      liveRegion: true,
      label: message,
      // The label above is the announcement; the banner's own text would be
      // read a second time.
      child: ExcludeSemantics(child: AppBanner.offline(body: message)),
    );
  }
}
