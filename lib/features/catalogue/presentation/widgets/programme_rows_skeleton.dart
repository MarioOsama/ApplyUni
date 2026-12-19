import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_skeleton_fractions.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/skeleton_bar.dart';
import 'package:flutter/widgets.dart';

/// Placeholders for a card of programme rows: U.7's section while it loads
/// (U.14) and P.2's list (P.7). Each row is two bars, the name and the
/// detail line; [rows] rows in one card.
///
/// Screen readers hear one "Loading".
class ProgrammeRowsSkeleton extends StatelessWidget {
  /// Creates [rows] placeholder rows.
  const ProgrammeRowsSkeleton({this.rows = 3, super.key});

  /// How many rows the card holds.
  final int rows;

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: AppColors.line, width: AppStrokes.hairline);
    return Semantics(
      label: context.l10n.loadingLabel,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: AppRadii.cardLargeBorder,
            border: Border.all(
              color: AppColors.line,
              width: AppStrokes.hairline,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows; i++)
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: i == 0 ? null : Border(top: side),
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.s16,
                      vertical: AppSpacing.s14,
                    ),
                    child: _Bars(index: i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row's two bars, under the shimmer; the widths vary by row, as the
/// card skeleton's do.
class _Bars extends StatelessWidget {
  const _Bars({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final widths = AppSkeletonFractions.rowLineA.length;
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBar(
            fraction: AppSkeletonFractions.rowLineA[index % widths],
            height: AppSizes.skeletonBar,
            color: AppColors.line,
          ),
          SizedBox(height: AppSpacing.s6),
          SkeletonBar(
            fraction: AppSkeletonFractions.rowLineB[index % widths],
            height: AppSizes.skeletonBarSmall,
            color: AppColors.skeletonSoft,
          ),
        ],
      ),
    );
  }
}
