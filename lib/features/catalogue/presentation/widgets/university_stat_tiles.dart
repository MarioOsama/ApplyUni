import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:flutter/widgets.dart';

/// U.7's "Fees from", "Students" and "Programmes" tiles (spec 005 US4,
/// research R8).
///
/// A tile whose value the catalogue doesn't send is left out and the
/// others close up from the start edge, in three equal columns as on
/// `AppUniversityCard.full`, so a tile is the same width with one value
/// missing or none (US4 #2). With no value at all there is no row: check
/// [hasAny] first. The fee prints as sent, left to right; counts use
/// Western digits.
class UniversityStatTiles extends StatelessWidget {
  /// Creates the tiles for [university].
  const UniversityStatTiles({required this.university, super.key});

  /// The university.
  final University university;

  /// The design's three columns.
  static const int columns = 3;

  /// Whether [university] has any value to show.
  static bool hasAny(University university) =>
      university.feeFrom != null ||
      university.studentCount != null ||
      university.programmeCount != null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fee = university.feeFrom;
    final students = university.studentCount;
    final programmes = university.programmeCount;
    final tiles = [
      if (fee != null)
        AppStatTile.outline(label: l10n.universityFeesFrom, value: ltr(fee)),
      if (students != null)
        AppStatTile.outline(
          label: l10n.universityStudents,
          value: CatalogueText.formatCount(students),
        ),
      if (programmes != null)
        AppStatTile.outline(
          label: l10n.programmesLabel,
          value: CatalogueText.formatCount(programmes),
        ),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < columns; i++) ...[
            if (i > 0) SizedBox(width: AppSpacing.s8),
            Expanded(
              child: i < tiles.length ? tiles[i] : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }
}
