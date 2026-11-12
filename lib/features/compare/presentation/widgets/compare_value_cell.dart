import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_tap_area.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/comparison_table.dart';
import 'package:flutter/material.dart';

/// One programme's value in one row of the comparison (C.1).
///
/// Values that differ are bold; values the same for all are grey; a missing
/// value reads "Not listed" in grey (FR-027). The fee is the row the design
/// stresses, with a larger figure. The values arrive already bidi-isolated
/// (`ComparisonText`), so they keep their direction in Arabic.
///
/// A screen reader hears the cell as "{university}, {value}": the row's
/// label has been read just before it, and the university says which
/// column the value is in. The programme row's cells are buttons that open
/// the programme ([onOpen]).
class CompareValueCell extends StatelessWidget {
  /// Creates the cell for programme [index] of [row].
  const CompareValueCell({
    required this.row,
    required this.index,
    required this.columnName,
    this.onOpen,
    super.key,
  });

  /// The row.
  final ComparisonRow row;

  /// Which programme's value this is.
  final int index;

  /// The column's university, for screen readers.
  final String columnName;

  /// Opens the programme, for the programme row; null for a plain value.
  final VoidCallback? onOpen;

  /// The space the cell keeps at both sides of its text.
  static double get horizontalPadding => AppSpacing.s8 * 2;

  /// The text style of programme [index]'s value in [row]: bold when the
  /// values differ, grey when they are the same or missing.
  ///
  /// Public so the table can measure its longest words in the very style
  /// they are drawn in.
  static TextStyle styleOf(
    BuildContext context,
    ComparisonRow row,
    int index,
  ) {
    final text = context.appText;
    final colors = context.appColors;
    final isFee = row.kind == ComparisonRowKind.fee;
    // The fee row sits on Blush, where Slate misses AA (R6).
    final grey = isFee ? colors.textSecondaryOnTint : colors.textSecondary;
    return switch (row.values[index]) {
      null => text.label.copyWith(
        fontWeight: AppFontWeights.regular,
        color: grey,
      ),
      _ when row.allSame => (isFee ? text.button : text.label).copyWith(
        fontWeight: isFee ? AppFontWeights.bold : AppFontWeights.semiBold,
        color: grey,
      ),
      _ => (isFee ? text.button : text.label).copyWith(
        fontWeight: isFee ? AppFontWeights.black : AppFontWeights.bold,
        color: colors.textPrimary,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = row.values[index];
    final style = styleOf(context, row, index);
    final shown = value ?? l10n.compareNotListed;
    final cell = Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s12,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(shown, style: style),
      ),
    );
    final label = '$columnName, $shown';
    final onOpen = this.onOpen;
    if (onOpen == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: cell,
      );
    }
    return CompareTapArea(
      onTap: onOpen,
      semanticLabel: label,
      child: ConstrainedBox(
        // A one-line name still gives a full-size target.
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: cell,
      ),
    );
  }
}
