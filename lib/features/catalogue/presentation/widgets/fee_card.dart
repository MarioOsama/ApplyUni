import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:flutter/widgets.dart';

/// P.1's fee card (spec 005 FR-020): "Tuition per year", the fee as sent
/// as the big figure (left to right in both languages), the scholarship
/// line when there is one, and the note that the counsellor confirms the
/// currency.
///
/// The fee figure never changes for a scholarship: the line under it says
/// what the catalogue sends ("10% discount, $4170 after discount per
/// year."), or "{n}% scholarship" with only a percentage (Maro,
/// 2026-11-07). P.10's badge and struck-through fee are not built.
///
/// With no fee the card is left out: the page checks [shows].
class FeeCard extends StatelessWidget {
  /// Creates the card for [programme], which [shows].
  const FeeCard({required this.programme, super.key});

  /// The programme.
  final Programme programme;

  /// Whether [programme] has a fee to show.
  static bool shows(Programme programme) => programme.fee != null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fee = programme.fee;
    if (fee == null) return const SizedBox.shrink();
    final scholarship = programme.scholarship;
    return AppStatTile.fee(
      label: l10n.programmeTuitionPerYear,
      value: fee,
      highlight: scholarship == null
          ? null
          : CatalogueText.scholarshipText(l10n, scholarship),
      note: l10n.programmeFeeNote,
    );
  }
}
