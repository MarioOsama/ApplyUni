import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The banner at the top of Review after a send that didn't go through:
/// the error banner when it failed (AP.11), the offline one when the phone
/// was offline and nothing was sent (AP.12). Everything is kept either way.
class SendFailedBanner extends StatelessWidget {
  /// Creates the banner; [offline] picks AP.12's.
  const SendFailedBanner({required this.offline, super.key});

  /// Whether the phone was offline rather than the send failing.
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return offline
        ? AppBanner.offline(body: l10n.applyOffline)
        : AppBanner.error(
            title: l10n.applySendFailedTitle,
            body: l10n.applySendFailedBody,
          );
  }
}
