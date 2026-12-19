import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:flutter/widgets.dart';

/// P.1's Duration, Study mode and Intakes tiles (spec 005 FR-020, R10).
///
/// Each is left out when the catalogue has no value. Duration and Study
/// mode sit side by side, each half the row; with Study mode shown,
/// Intakes takes the full row under them (P.10). Without Study mode,
/// Intakes sits beside Duration (P.1). A lone half tile keeps its half,
/// from the start edge. Tiles in a row share the tallest one's height.
///
/// Values print as sent, left to right in both languages; a duration that
/// is a number of years reads "{n} years".
class ProgrammeTiles extends StatelessWidget {
  /// Creates the tiles for [programme], which [shows].
  const ProgrammeTiles({required this.programme, super.key});

  /// The programme.
  final Programme programme;

  /// Whether [programme] has any of the three values.
  static bool shows(Programme programme) =>
      programme.duration != null ||
      programme.studyMode != null ||
      programme.intakes != null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final duration = programme.duration;
    final studyMode = programme.studyMode;
    final intakes = programme.intakes;
    final durationTile = duration == null
        ? null
        : AppStatTile.detail(
            label: l10n.programmeDuration,
            value: CatalogueText.durationText(l10n, duration),
            icon: AppIcons.clock,
          );
    final studyModeTile = studyMode == null
        ? null
        : AppStatTile.detail(
            label: l10n.programmeStudyMode,
            value: ltr(studyMode),
            icon: AppIcons.bookOpen,
          );
    final intakesTile = intakes == null
        ? null
        : AppStatTile.detail(
            label: l10n.programmeIntakes,
            value: ltr(intakes),
            icon: AppIcons.calendar,
          );

    // Study mode shown, or nothing beside it: Intakes takes its own row.
    final intakesAlone =
        intakesTile != null && (studyModeTile != null || durationTile == null);
    final pair = [
      ?durationTile,
      ?studyModeTile,
      if (!intakesAlone) ?intakesTile,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pair.isNotEmpty) _Pair(tiles: pair),
        if (pair.isNotEmpty && intakesAlone) SizedBox(height: AppSpacing.s10),
        if (intakesAlone) intakesTile,
      ],
    );
  }
}

/// One or two tiles, each half the row, the same height.
class _Pair extends StatelessWidget {
  const _Pair({required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: tiles.first),
          SizedBox(width: AppSpacing.s10),
          Expanded(
            child: tiles.length > 1 ? tiles[1] : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
