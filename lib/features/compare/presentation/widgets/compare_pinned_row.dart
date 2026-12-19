import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:flutter/material.dart';

/// One row of the comparison table: a label that stays at the start of the
/// screen, and the programmes' cells, which scroll sideways under it
/// (C.1, research R10).
///
/// Every row of a table holds the same [controller], the one of the single
/// horizontal scroll view around them. The row is part of that scroll
/// view's content, so the row's height is the tallest of its cells and the
/// label, by construction, and one drag scrolls every row together. What
/// makes the label stay: it is shifted along by the scroll offset, in the
/// direction the scroll moved it away from, and the cells are clipped at
/// the label's edge instead of drawn under it. Both follow the controller
/// without rebuilding the cells.
///
/// The label's slot takes [labelWidth]; each cell takes its entry of
/// [columnWidths]. In Arabic the label sits at the right, and the first
/// programme next to it.
class ComparePinnedRow extends StatelessWidget {
  /// Creates a row of [label] and [cells].
  const ComparePinnedRow({
    required this.controller,
    required this.label,
    required this.labelWidth,
    required this.cells,
    required this.columnWidths,
    this.background,
    this.divider = true,
    super.key,
  });

  /// The table's horizontal scroll controller.
  final ScrollController controller;

  /// The pinned label.
  final Widget label;

  /// The width of the label's slot.
  final double labelWidth;

  /// One widget per programme, each given its width from [columnWidths].
  final List<Widget> cells;

  /// The width of each programme's column, one per cell.
  final List<double> columnWidths;

  /// The row's fill (the fee row's Blush), or null for the card's white.
  final Color? background;

  /// Whether a Line hairline runs along the bottom of the row.
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return DecoratedBox(
      // In front, so the label's and the cells' fills never hide it.
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: divider
            ? Border(
                bottom: BorderSide(
                  color: AppColors.line,
                  width: AppStrokes.hairline,
                ),
              )
            : null,
      ),
      child: ColoredBox(
        color: background ?? AppColors.white,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Pinned(
                controller: controller,
                rtl: rtl,
                child: SizedBox(
                  width: labelWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      // The line between the label and the cells, which
                      // stays with the label while the cells slide under it.
                      color: background ?? AppColors.white,
                      border: BorderDirectional(
                        end: BorderSide(
                          color: AppColors.line,
                          width: AppStrokes.hairline,
                        ),
                      ),
                    ),
                    child: label,
                  ),
                ),
              ),
              ClipRect(
                clipper: _CellsClipper(controller: controller, rtl: rtl),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < cells.length; i++)
                      SizedBox(
                        width: columnWidths[i],
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: i == 0
                                ? null
                                : BorderDirectional(
                                    start: BorderSide(
                                      color: AppColors.line,
                                      width: AppStrokes.hairline,
                                    ),
                                  ),
                          ),
                          child: cells[i],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// How far the table has scrolled; 0 before the scroll view has a position.
double _scrolled(ScrollController controller) =>
    controller.hasClients && controller.position.hasPixels
    ? controller.offset
    : 0;

// Moves the label back by what the scroll moved it: scrolling pushes the
// content toward the start in both directions, so the shift is toward the
// end, which is +x in English and -x in Arabic.
class _Pinned extends StatelessWidget {
  const _Pinned({
    required this.controller,
    required this.rtl,
    required this.child,
  });

  final ScrollController controller;
  final bool rtl;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      child: child,
      builder: (context, child) {
        final shift = _scrolled(controller);
        return Transform.translate(
          offset: Offset(rtl ? -shift : shift, 0),
          child: child,
        );
      },
    );
  }
}

// Cuts the cells off where the pinned label begins to cover them. The cells
// start at the label's end edge, so the scroll offset is how much of their
// start edge is hidden.
class _CellsClipper extends CustomClipper<Rect> {
  _CellsClipper({required this.controller, required this.rtl})
    : super(reclip: controller);

  final ScrollController controller;
  final bool rtl;

  @override
  Rect getClip(Size size) {
    final hidden = _scrolled(controller);
    return rtl
        ? Rect.fromLTRB(0, 0, size.width - hidden, size.height)
        : Rect.fromLTRB(hidden, 0, size.width, size.height);
  }

  @override
  bool shouldReclip(_CellsClipper oldClipper) =>
      oldClipper.controller != controller || oldClipper.rtl != rtl;
}
