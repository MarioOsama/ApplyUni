import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The widths of the comparison table's label column and programme
/// columns (spec 006, C.1; Maro, 2026-11-12: fit the longest word).
///
/// Each column is as narrow as the design says (its minimum) unless its
/// longest single word needs more at the current text scale, so a word is
/// never split across lines. The columns are shared out the table's
/// available width, so with ordinary content they come out exactly as the
/// frame draws them.
@immutable
class CompareColumnWidths {
  /// Creates the widths of a label column and one column per programme.
  const CompareColumnWidths({required this.label, required this.columns});

  /// Works out the widths.
  ///
  /// [labelNeed] and [columnNeeds] are what each column's longest word
  /// asks for (see [widestWord], plus the cell's padding);
  /// [labelMin] and [columnMin] are the narrowest a column may be. When
  /// the columns need less than [available] they share what is left, so
  /// the table fills the card; when they need more, the table is wider
  /// than the card and scrolls.
  factory CompareColumnWidths.fit({
    required double available,
    required double labelMin,
    required double columnMin,
    required double labelNeed,
    required List<double> columnNeeds,
  }) {
    final label = math.max(labelMin, labelNeed);
    final needs = [for (final need in columnNeeds) math.max(columnMin, need)];
    if (needs.isEmpty) {
      return CompareColumnWidths(label: label, columns: needs);
    }
    final needed = needs.fold<double>(0, (sum, need) => sum + need);
    final extra = math.max(0, available - label - needed) / needs.length;
    return CompareColumnWidths(
      label: label,
      columns: [for (final need in needs) need + extra],
    );
  }

  /// The width of the label column.
  final double label;

  /// The width of each programme's column, in order.
  final List<double> columns;

  /// The width of the whole table.
  double get total =>
      columns.fold<double>(label, (sum, column) => sum + column);

  /// The width of the widest single word of [text] in [style], at [scaler]
  /// and in [direction].
  ///
  /// Words are what a line may break between: runs of ASCII whitespace
  /// separate them, and a no-break space does not. The result is rounded
  /// up, so a word never misses its column by a rounding error.
  static double widestWord(
    String text,
    TextStyle style, {
    required TextScaler scaler,
    required TextDirection direction,
  }) {
    var widest = 0.0;
    for (final word in text.split(_whitespace)) {
      if (word.isEmpty) continue;
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textScaler: scaler,
        textDirection: direction,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    return widest.ceilToDouble();
  }

  static final RegExp _whitespace = RegExp('[ \t\n\r]+');
}
