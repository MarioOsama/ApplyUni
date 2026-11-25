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

/// MA.4: the Applications list's placeholders while it loads, [cards] cards
/// each with a title bar, a field bar, two logo blocks and a date bar, under
/// a shimmer.
///
/// Screen readers hear one "Loading your applications" instead of the
/// shapes.
class ApplicationsSkeleton extends StatelessWidget {
  /// Creates the placeholders; MA.4 draws three.
  const ApplicationsSkeleton({this.cards = 3, super.key});

  /// How many cards to draw.
  final int cards;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      container: true,
      label: context.l10n.applicationsLoading,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenMargin,
          vertical: AppSpacing.s16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < cards; i++) ...[
              if (i > 0) SizedBox(height: AppSpacing.s12),
              _SkeletonCard(
                strong: colors.shimmerBase,
                soft: colors.shimmerHighlight,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// The card's white fill and border sit outside the shimmer, which would
// paint them grey.
class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.strong, required this.soft});

  final Color strong;
  final Color soft;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsetsDirectional.all(AppSpacing.cardPadding),
    decoration: BoxDecoration(
      color: AppColors.white,
      border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
      borderRadius: AppRadii.cardBorder,
    ),
    child: AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _bar(
            AppSkeletonFractions.applicationTitle,
            AppSizes.skeletonBarTitle,
            strong,
          ),
          SizedBox(height: AppSpacing.s8),
          _bar(
            AppSkeletonFractions.applicationSubtitle,
            AppSizes.skeletonBarSmall,
            soft,
          ),
          SizedBox(height: AppSpacing.s14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  for (var i = 0; i < 2; i++) _logo(),
                ],
              ),
              Expanded(
                child: _bar(
                  AppSkeletonFractions.applicationSent,
                  AppSizes.skeletonBarSmall,
                  soft,
                  alignment: AlignmentDirectional.centerEnd,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _logo() => SizedBox.square(
    dimension: AppSizes.logoBar,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: strong,
        borderRadius: AppRadii.logoBorder,
      ),
    ),
  );

  Widget _bar(
    double fraction,
    double height,
    Color color, {
    AlignmentGeometry alignment = AlignmentDirectional.centerStart,
  }) => FractionallySizedBox(
    widthFactor: fraction,
    alignment: alignment,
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
