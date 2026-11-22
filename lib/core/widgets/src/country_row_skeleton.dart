import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_skeleton_fractions.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/app_shimmer.dart';
import 'package:apply_uni_app/core/widgets/src/country_row.dart';
import 'package:apply_uni_app/core/widgets/src/field_box_style.dart';
import 'package:flutter/material.dart';

/// The country sheet's loading state: [rowCount] row-shaped placeholders
/// in one card, under a shimmer.
///
/// Screen readers hear one "Loading" node instead of the shapes.
class CountryRowSkeletons extends StatelessWidget {
  /// Creates the placeholder list.
  const CountryRowSkeletons({this.rowCount = 8, super.key});

  /// How many rows to draw.
  final int rowCount;

  @override
  Widget build(BuildContext context) {
    final bar = context.appColors.shimmerBase;
    return Semantics(
      container: true,
      label: context.l10n.loadingLabel,
      excludeSemantics: true,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsetsDirectional.only(
          top: AppSpacing.s14,
          start: AppSpacing.screenMargin,
          end: AppSpacing.screenMargin,
          bottom: AppSpacing.sectionGap,
        ),
        child: Column(
          children: [
            for (var i = 0; i < rowCount; i++)
              _SkeletonRow(
                position: CountryRowPosition.of(i, rowCount),
                widthFactor: AppSkeletonFractions
                    .rowLineA[i % AppSkeletonFractions.rowLineA.length],
                color: bar,
              ),
          ],
        ),
      ),
    );
  }
}

/// One placeholder row, with the card border of its [position] as
/// [CountryRow] draws it.
class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({
    required this.position,
    required this.widthFactor,
    required this.color,
  });

  final CountryRowPosition position;
  final double widthFactor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: AppColors.line, width: AppStrokes.hairline);
    final topRounded =
        position == CountryRowPosition.only ||
        position == CountryRowPosition.first;
    final bottomRounded =
        position == CountryRowPosition.only ||
        position == CountryRowPosition.last;
    return Container(
      constraints: BoxConstraints(minHeight: fieldMinHeight),
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.rowPaddingX,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: topRounded ? AppRadii.card : Radius.zero,
          bottom: bottomRounded ? AppRadii.card : Radius.zero,
        ),
        border: Border(
          top: side,
          left: side,
          right: side,
          bottom: bottomRounded ? side : BorderSide.none,
        ),
      ),
      alignment: AlignmentDirectional.centerStart,
      child: AppShimmer(
        child: FractionallySizedBox(
          widthFactor: widthFactor,
          child: SizedBox(
            height: AppSizes.skeletonBar,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: AppRadii.pillBorder,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
