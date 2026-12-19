import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_skeleton_fractions.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// F.4: the Saved list's placeholders while it loads, a card of [rows] rows
/// each with a logo block and two bars, under a shimmer.
///
/// Screen readers hear one "Loading" instead of the shapes.
class SavedSkeleton extends StatelessWidget {
  /// Creates the placeholders.
  const SavedSkeleton({this.rows = 3, super.key});

  /// How many rows F.4 draws.
  final int rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    // The widths vary by row, so the bars read as text.
    final lines = AppSkeletonFractions.rowLineA.length;
    final hairline = BorderSide(
      color: AppColors.line,
      width: AppStrokes.hairline,
    );
    return Semantics(
      container: true,
      label: context.l10n.loadingLabel,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenMargin,
          vertical: AppSpacing.s16,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(
              color: AppColors.line,
              width: AppStrokes.hairline,
            ),
            borderRadius: AppRadii.cardBorder,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows; i++)
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: i == 0 ? null : Border(top: hairline),
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.s16,
                      vertical: AppSpacing.s14,
                    ),
                    child: AppShimmer(
                      child: Row(
                        children: [
                          SizedBox.square(
                            dimension: AppSizes.logoRow,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.shimmerBase,
                                borderRadius: AppRadii.logoBorder,
                              ),
                            ),
                          ),
                          SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _Bar(
                                  fraction:
                                      AppSkeletonFractions.rowLineA[i % lines],
                                  height: AppSizes.skeletonBar,
                                  color: colors.shimmerBase,
                                ),
                                SizedBox(height: AppSpacing.s6),
                                _Bar(
                                  fraction:
                                      AppSkeletonFractions.rowLineB[i % lines],
                                  height: AppSizes.skeletonBarSmall,
                                  color: colors.shimmerHighlight,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// A rounded bar [fraction] of the width it is given, from the start edge.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.fraction,
    required this.height,
    required this.color,
  });

  final double fraction;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: fraction,
    alignment: AlignmentDirectional.centerStart,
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
