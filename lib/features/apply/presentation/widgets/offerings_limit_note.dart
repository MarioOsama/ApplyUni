import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// AP.4's note: 5 universities are ticked, the most for one application,
/// and the other rows are disabled (spec 006 US1 #3, FR-004).
class OfferingsLimitNote extends StatelessWidget {
  /// Creates the note.
  const OfferingsLimitNote({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppBanner.info(
      title: l10n.applyLimitTitle,
      body: l10n.applyLimitBody,
    );
  }
}
