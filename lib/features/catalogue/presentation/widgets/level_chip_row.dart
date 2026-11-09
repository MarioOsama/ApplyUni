import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:flutter/widgets.dart';

/// The level chips of Explore (U.1) and the field results (U.2): one chip
/// per level with programmes, in study order, in the app's language
/// (spec 005 FR-010, research R7).
///
/// One chip at most is chosen; tapping it again clears it, back to every
/// level. The row scrolls sideways inside the screen margins and starts at
/// the start edge, so it runs from the right in Arabic.
class LevelChipRow extends StatelessWidget {
  /// Creates the row over [levels], with [selectedId] chosen (null: none).
  ///
  /// [inHeader] draws U.2's smaller chips, which sit on the white header
  /// with no fill; U.1's sit on the page in the larger size.
  const LevelChipRow({
    required this.levels,
    required this.selectedId,
    required this.onChanged,
    this.inHeader = false,
    super.key,
  });

  /// The visible levels, in study order.
  final List<Level> levels;

  /// The chosen level's id, or null for every level.
  final int? selectedId;

  /// Called with the newly chosen level's id, or null when the chosen chip
  /// is tapped again.
  final ValueChanged<int?> onChanged;

  /// Whether the chips are U.2's in-header size (`AppChip.sm`).
  final bool inHeader;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenMargin,
      ),
      child: Row(
        children: [
          for (final (i, level) in levels.indexed) ...[
            if (i > 0) SizedBox(width: AppSpacing.s8),
            _chip(
              key: ValueKey('level-${level.id}'),
              label: CatalogueText.levelName(level, locale),
              selected: level.id == selectedId,
              onSelected: (selected) => onChanged(selected ? level.id : null),
            ),
          ],
        ],
      ),
    );
  }

  Widget _chip({
    required Key key,
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) => inHeader
      ? AppChip.sm(
          key: key,
          label: label,
          selected: selected,
          onSelected: onSelected,
        )
      : AppChip.md(
          key: key,
          label: label,
          selected: selected,
          onSelected: onSelected,
        );
}
