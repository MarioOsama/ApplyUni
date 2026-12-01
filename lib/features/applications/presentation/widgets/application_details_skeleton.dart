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

/// The placeholders of one application's details while it loads: the
/// programme card (a title bar, a field bar and a date bar), a heading
/// bar, and [rows] university rows, under a shimmer (spec 007 US2).
///
/// Screen readers hear one "Loading this application" instead of the
/// shapes.
class ApplicationDetailsSkeleton extends StatelessWidget {
  /// Creates the placeholders; the details draw three university rows.
  const ApplicationDetailsSkeleton({this.rows = 3, super.key});

  /// How many university rows to draw.
  final int rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final strong = colors.shimmerBase;
    final soft = colors.shimmerHighlight;
    return Semantics(
      container: true,
      label: context.l10n.applicationsDetailLoading,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Box(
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
                _bar(
                  AppSkeletonFractions.applicationSent,
                  AppSizes.skeletonBarSmall,
                  soft,
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.sectionGap),
          AppShimmer(
            child: _bar(
              AppSkeletonFractions.applicationSubtitle,
              AppSizes.skeletonBarSection,
              strong,
            ),
          ),
          SizedBox(height: AppSpacing.s12),
          _Box(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.rowPaddingX,
            ),
            child: Column(
              children: [
                for (var i = 0; i < rows; i++) ...[
                  if (i > 0) const _Divider(),
                  _Row(strong: strong, soft: soft),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _bar(double fraction, double height, Color color) =>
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

// A card's white fill and border sit outside the shimmer, which would
// paint them grey.
class _Box extends StatelessWidget {
  const _Box({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding ?? EdgeInsetsDirectional.all(AppSpacing.cardPadding),
    decoration: BoxDecoration(
      color: AppColors.white,
      border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
      borderRadius: AppRadii.cardBorder,
    ),
    child: AppShimmer(child: child),
  );
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      Container(height: AppStrokes.hairline, color: AppColors.line);
}

// A logo block with a name bar over a fee bar.
class _Row extends StatelessWidget {
  const _Row({required this.strong, required this.soft});

  final Color strong;
  final Color soft;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.rowPaddingY),
    child: Row(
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
          child: Column(
            children: [
              ApplicationDetailsSkeleton._bar(
                AppSkeletonFractions.headerTitle,
                AppSizes.skeletonBar,
                strong,
              ),
              SizedBox(height: AppSpacing.s6),
              ApplicationDetailsSkeleton._bar(
                AppSkeletonFractions.headerSubtitle,
                AppSizes.skeletonBarSmall,
                soft,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
