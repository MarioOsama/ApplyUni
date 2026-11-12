import 'dart:math' as math;

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_column_widths.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_header_cell.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_pinned_row.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_value_cell.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/comparison_table.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/short_university_name.dart';
import 'package:flutter/material.dart';

/// The comparison as a table (C.1 – C.3): a header row of the programmes'
/// universities, then one row per [ComparisonRow] with its label at the
/// start.
///
/// The programme columns share the card's width when three of them fit
/// beside the label (the 402 pt design frame does); on a narrower phone, or
/// at a large text scale, each column keeps its minimum width and the
/// table scrolls sideways with the labels fixed at the start (FR-031). In
/// Arabic the label is at the right and the columns run right to left.
///
/// The label and column minimum widths follow the text scale, and each
/// column is widened just enough for its longest word to fit on one line
/// (`CompareColumnWidths`; Maro, 2026-11-12), so "Programme" or "Software"
/// is never split across lines.
///
/// For a screen reader each row reads as its label, then each programme's
/// value prefixed with its university ("APU, 5800"), so the columns stay
/// identifiable. The header row reads each column's university (a button
/// that opens the programme) and its remove button.
class CompareTableView extends StatefulWidget {
  /// Creates the table for [programmes], whose rows [table] holds.
  const CompareTableView({
    required this.programmes,
    required this.table,
    required this.onOpen,
    required this.onRemove,
    super.key,
  });

  /// The compared programmes, one column each, in order.
  final List<ComparedProgramme> programmes;

  /// The rows, in the same programme order.
  final ComparisonTable table;

  /// Opens the programme with the given id.
  final ValueChanged<int> onOpen;

  /// Takes the programme with the given id out of the comparison.
  final ValueChanged<int> onRemove;

  @override
  State<CompareTableView> createState() => _CompareTableViewState();
}

class _CompareTableViewState extends State<CompareTableView> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final labelWidth = scaler.scale(AppSizes.compareLabelWidth);
    final minColumn = scaler.scale(AppSizes.compareColumnMin);
    final rows = widget.table.visibleRows;
    final needs = _needs(context, rows);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
        borderRadius: AppRadii.cardLargeBorder,
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The card's width when the columns fit; else as wide as they need.
          final widths = CompareColumnWidths.fit(
            available: constraints.maxWidth,
            labelMin: labelWidth,
            columnMin: minColumn,
            labelNeed: needs.label,
            columnNeeds: needs.columns,
          );
          final width = math.max(constraints.maxWidth, widths.total);
          return SingleChildScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            // Clamped everywhere: the pinned labels are placed from the
            // offset, which a bounce would push past the edge.
            physics: const ClampingScrollPhysics(),
            child: SizedBox(
              width: width,
              child: Column(
                children: [
                  ComparePinnedRow(
                    controller: _controller,
                    labelWidth: widths.label,
                    columnWidths: widths.columns,
                    label: const SizedBox.shrink(),
                    cells: [
                      for (final entry in widget.programmes)
                        CompareHeaderCell(
                          key: ValueKey(entry.id),
                          programme: entry,
                          onOpen: () => widget.onOpen(entry.id),
                          onRemove: () => widget.onRemove(entry.id),
                        ),
                    ],
                  ),
                  for (var r = 0; r < rows.length; r++)
                    _row(context, rows[r], widths, r),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // The space around a row label, which its column's width must leave.
  double get _labelPadding => AppSpacing.s12;

  /// What the longest word of each column asks for, padding included.
  ({double label, List<double> columns}) _needs(
    BuildContext context,
    List<ComparisonRow> rows,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final notListed = context.l10n.compareNotListed;
    double word(String text, TextStyle style) => CompareColumnWidths.widestWord(
      text,
      style,
      scaler: scaler,
      direction: direction,
    );
    final labelStyle = context.appText.label;
    var label = 0.0;
    for (final row in rows) {
      label = math.max(label, word(row.label, labelStyle));
    }
    final columns = <double>[];
    for (var i = 0; i < widget.programmes.length; i++) {
      var widest = 0.0;
      for (final row in rows) {
        final style = CompareValueCell.styleOf(context, row, i);
        widest = math.max(widest, word(row.values[i] ?? notListed, style));
      }
      columns.add(widest + CompareValueCell.horizontalPadding);
    }
    return (label: label + 2 * _labelPadding, columns: columns);
  }

  Widget _row(
    BuildContext context,
    ComparisonRow row,
    CompareColumnWidths widths,
    int position,
  ) {
    final isFee = row.kind == ComparisonRowKind.fee;
    final colors = context.appColors;
    return ComparePinnedRow(
      key: ValueKey(row.kind),
      controller: _controller,
      labelWidth: widths.label,
      columnWidths: widths.columns,
      // The table's last row has the card's own border under it.
      divider: position < widget.table.visibleRows.length - 1,
      // Blush in every frame: the fee is what students compare first.
      background: isFee ? AppColors.blush : null,
      label: Semantics(
        container: true,
        child: Padding(
          padding: EdgeInsetsDirectional.all(_labelPadding),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              row.label,
              style: context.appText.label.copyWith(
                // The fee row sits on Blush, where Slate misses AA (R6).
                color: isFee
                    ? colors.textSecondaryOnTint
                    : colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
      cells: [
        for (var i = 0; i < widget.programmes.length; i++)
          CompareValueCell(
            key: ValueKey(widget.programmes[i].id),
            row: row,
            index: i,
            columnName: shortUniversityName(
              widget.programmes[i].programme.university.name,
            ),
            onOpen: row.kind == ComparisonRowKind.programme
                ? () => widget.onOpen(widget.programmes[i].id)
                : null,
          ),
      ],
    );
  }
}
