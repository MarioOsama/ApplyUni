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

/// D.11: My documents' placeholders while it loads: two group labels, the
/// first over one file row and the second over one, under a shimmer.
///
/// The frame draws two rows under the second label (the older design had
/// several attachments); a slot holds one file now, so each group has one.
/// Screen readers hear one "Loading your documents" instead of the shapes.
///
/// It has no side padding: the page's body already insets it.
class DocumentsSkeleton extends StatelessWidget {
  /// Creates the placeholders.
  const DocumentsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      container: true,
      label: context.l10n.documentsLoading,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsetsDirectional.only(top: AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Group(
              labelFraction: AppSkeletonFractions.documentLabelShort,
              strong: colors.shimmerBase,
              soft: colors.shimmerHighlight,
            ),
            SizedBox(height: AppSpacing.s12),
            _Group(
              labelFraction: AppSkeletonFractions.documentLabelLong,
              strong: colors.shimmerBase,
              soft: colors.shimmerHighlight,
            ),
          ],
        ),
      ),
    );
  }
}

// A label bar over a card with one row. The card's white fill and border sit
// outside the shimmer, which would paint them grey.
class _Group extends StatelessWidget {
  const _Group({
    required this.labelFraction,
    required this.strong,
    required this.soft,
  });

  final double labelFraction;
  final Color strong;
  final Color soft;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppShimmer(
        child: _bar(labelFraction, AppSizes.skeletonBarTitle, strong),
      ),
      SizedBox(height: AppSpacing.s12),
      Container(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.rowPaddingX,
          vertical: AppSpacing.rowPaddingY,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
          borderRadius: AppRadii.cardBorder,
        ),
        child: AppShimmer(
          child: Row(
            children: [
              SizedBox.square(
                dimension: AppSizes.iconBubble,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: strong,
                    borderRadius: AppRadii.bubbleBorder,
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _bar(
                      AppSkeletonFractions.documentName,
                      AppSizes.skeletonBar,
                      strong,
                    ),
                    SizedBox(height: AppSpacing.s8),
                    _bar(
                      AppSkeletonFractions.documentMeta,
                      AppSizes.skeletonBarSmall,
                      soft,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _bar(double fraction, double height, Color color) =>
      FractionallySizedBox(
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
