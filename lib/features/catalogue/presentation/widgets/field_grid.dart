import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_tile_grid.dart';
import 'package:flutter/widgets.dart';

/// Explore's "Browse by field" (U.1): the heading, then the first
/// [maxTiles] fields as tiles (spec 005 US3, FR-011, FR-041).
///
/// With more fields than that, the heading ends with "See all {n}", which
/// opens All fields (U.17), as the Universities heading's link opens the
/// list. The programme count moved to U.17 (Maro, 2026-11-09: FR-012).
class FieldGrid extends StatelessWidget {
  /// Creates the section over [fields], opening a field with [onField] and
  /// every field with [onSeeAll].
  const FieldGrid({
    required this.fields,
    required this.onField,
    required this.onSeeAll,
    super.key,
  });

  /// Every field, in catalogue order.
  final List<Field> fields;

  /// Opens the field with this id (U.2).
  final ValueChanged<int> onField;

  /// Opens All fields (U.17).
  final VoidCallback onSeeAll;

  /// How many tiles Explore shows (Maro, 2026-11-09).
  static const int maxTiles = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = fields.length;
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenMargin,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.exploreBrowseByField,
                    style: context.appText.heading.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ),
              ),
              if (count > maxTiles) ...[
                SizedBox(width: AppSpacing.s12),
                AppTextLink(
                  label: l10n.exploreSeeAll(count),
                  semanticLabel: l10n.exploreSeeAllFieldsLabel(count),
                  onTap: onSeeAll,
                ),
              ],
            ],
          ),
          SizedBox(height: AppSpacing.s12),
          FieldTileGrid(
            fields: fields.take(maxTiles).toList(),
            onField: onField,
          ),
        ],
      ),
    );
  }
}
