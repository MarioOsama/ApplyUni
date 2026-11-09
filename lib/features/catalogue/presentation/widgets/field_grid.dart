import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_icons.dart';
import 'package:flutter/widgets.dart';

/// Explore's "Browse by field" (U.1): the heading with the programme count
/// at the end, over every field as a tile, two to a row (spec 005 US3,
/// FR-011, FR-012).
///
/// Names show as the catalogue spells them, in both languages (R5). The
/// two tiles of a row share the taller one's height, as the frame draws
/// them, and a long name wraps instead of being cut, so the grid never
/// overflows at a large text scale.
class FieldGrid extends StatelessWidget {
  /// Creates the grid over [fields], with [programmeCount] next to the
  /// heading, opening a field with [onField].
  const FieldGrid({
    required this.fields,
    required this.programmeCount,
    required this.onField,
    super.key,
  });

  /// Every field, in catalogue order.
  final List<Field> fields;

  /// The programmes at the chosen level, or in all (FR-012).
  final int programmeCount;

  /// Opens the field with this id (U.2).
  final ValueChanged<int> onField;

  /// How many tiles a row holds.
  static const int columns = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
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
                    style: text.heading.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.s12),
              Text(
                l10n.programmeCount(
                  programmeCount,
                  CatalogueText.formatCount(programmeCount),
                ),
                style: text.label.copyWith(color: AppColors.raspberryDeep),
              ),
            ],
          ),
          for (var start = 0; start < fields.length; start += columns) ...[
            SizedBox(height: start == 0 ? AppSpacing.s12 : AppSpacing.s10),
            _row(fields.skip(start).take(columns).toList()),
          ],
        ],
      ),
    );
  }

  Widget _row(List<Field> row) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < columns; i++) ...[
          if (i > 0) SizedBox(width: AppSpacing.s10),
          Expanded(
            child: i < row.length
                ? AppFieldTile(
                    key: ValueKey('field-${row[i].id}'),
                    // English in both languages: isolated, so an Arabic
                    // layout keeps its punctuation in place.
                    label: isolate(row[i].displayName),
                    icon: fieldIcon(row[i].key),
                    onTap: () => onField(row[i].id),
                  )
                // An odd last tile keeps its column's width.
                : const SizedBox.shrink(),
          ),
        ],
      ],
    ),
  );
}
