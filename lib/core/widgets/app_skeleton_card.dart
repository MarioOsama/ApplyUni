import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_skeleton_fractions.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/app_shimmer.dart';
import 'package:flutter/material.dart';

/// A loading placeholder shaped like a university card: a logo block and
/// two lines, then [rows] text rows with a trailing block, under a shimmer
/// (C:SkeletonCard, FR-027).
///
/// Screen readers hear one "Loading" node instead of the shapes, so the
/// placeholder is never read as content.
class AppSkeletonCard extends StatelessWidget {
  /// Creates a skeleton with [rows] rows, 1 to 4 as the design draws.
  const AppSkeletonCard({this.rows = 2, super.key})
    : assert(rows >= minRows && rows <= maxRows, 'rows must be 1 to 4');

  /// The fewest rows the design draws.
  static const int minRows = 1;

  /// The most rows the design draws, one per width pair in
  /// [AppSkeletonFractions].
  static const int maxRows = 4;

  /// The number of text rows under the header.
  final int rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final strong = colors.shimmerBase;
    final soft = colors.shimmerHighlight;
    return Semantics(
      container: true,
      label: context.l10n.loadingLabel,
      excludeSemantics: true,
      // The card's own fill and border sit outside the shimmer, which would
      // otherwise paint them grey. A Container, so the hairline border
      // insets the content as the export's border-box does.
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
          borderRadius: AppRadii.cardLargeBorder,
        ),
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s14,
        ),
        child: AppShimmer(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SizedBox.square(
                    dimension: AppSizes.logoRow,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: strong,
                        borderRadius: AppRadii.logoBorder,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: _Lines(
                      first: AppSkeletonFractions.headerTitle,
                      firstHeight: AppSizes.skeletonBarTitle,
                      second: AppSkeletonFractions.headerSubtitle,
                      strong: strong,
                      soft: soft,
                    ),
                  ),
                ],
              ),
              for (var i = 0; i < rows; i++) ...[
                SizedBox(height: AppSpacing.s14),
                _Row(index: i, strong: strong, soft: soft),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One row: a text column of [AppSkeletonFractions.rowColumn] of the row's
/// width, and the trailing block at the end.
class _Row extends StatelessWidget {
  const _Row({required this.index, required this.strong, required this.soft});

  final int index;
  final Color strong;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    const lineA = AppSkeletonFractions.rowLineA;
    const lineB = AppSkeletonFractions.rowLineB;
    // The column is a share of the whole row, as in the export; Expanded
    // would take it from the row minus the trailing block instead.
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: constraints.maxWidth * AppSkeletonFractions.rowColumn,
            child: _Lines(
              first: lineA[index % lineA.length],
              firstHeight: AppSizes.skeletonBar,
              second: lineB[index % lineB.length],
              strong: strong,
              soft: soft,
            ),
          ),
          SizedBox(
            width: AppSizes.skeletonTrailingWidth,
            height: AppSizes.skeletonTrailingHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: strong,
                borderRadius: AppRadii.pillBorder,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two stacked bars at start-aligned fractions of the available width: a
/// strong one of [firstHeight] and a soft, small one.
class _Lines extends StatelessWidget {
  const _Lines({
    required this.first,
    required this.firstHeight,
    required this.second,
    required this.strong,
    required this.soft,
  });

  final double first;
  final double firstHeight;
  final double second;
  final Color strong;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _bar(first, firstHeight, strong),
        SizedBox(height: AppSpacing.s6),
        _bar(second, AppSizes.skeletonBarSmall, soft),
      ],
    );
  }

  // FractionallySizedBox centres by default; the bars start at the
  // reading edge, in both directions.
  Widget _bar(double widthFactor, double height, Color color) =>
      FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: widthFactor,
        child: SizedBox(
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: AppRadii.pillBorder,
            ),
          ),
        ),
      );
}
