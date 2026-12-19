import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_icons.dart';
import 'package:flutter/widgets.dart';

/// [fields] as tiles, two to a row: Explore's first 6 (U.1) and every field
/// on All fields (U.17; spec 005 US3, FR-011, FR-041).
///
/// Names show as the catalogue spells them, in both languages (R5). The
/// two tiles of a row share the taller one's height, as the frame draws
/// them, and a long name wraps instead of being cut, so the grid never
/// overflows at a large text scale. It has no margin of its own.
class FieldTileGrid extends StatelessWidget {
  /// Creates the grid over [fields], opening a field with [onField].
  const FieldTileGrid({
    required this.fields,
    required this.onField,
    super.key,
  });

  /// The fields to show, in catalogue order.
  final List<Field> fields;

  /// Opens the field with this id (U.2).
  final ValueChanged<int> onField;

  /// How many tiles a row holds.
  static const int columns = 2;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var start = 0; start < fields.length; start += columns) ...[
        if (start > 0) SizedBox(height: AppSpacing.s10),
        _row(fields.skip(start).take(columns).toList()),
      ],
    ],
  );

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
