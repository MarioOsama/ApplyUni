import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_rows_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/skeleton_bar.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_stat_tiles.dart';
import 'package:flutter/widgets.dart';

/// U.14's placeholders under the hero, while the university loads (spec
/// 005 US4): the logo and name, three tiles, three lines of description,
/// the "Programmes" heading with its pill, and a card of two rows.
///
/// The page draws the hero above it (the photo's placeholder, with back).
/// Screen readers hear one "Loading".
class UniversityDetailsSkeleton extends StatelessWidget {
  /// Creates the placeholders.
  const UniversityDetailsSkeleton({super.key});

  // U.14's bar widths, as shares of the width they are given.
  static const double _name = 0.55;
  static const double _place = 0.25;
  static const double _tileLabel = 0.70;
  static const double _tileValue = 0.45;
  static const List<double> _lines = [1, 0.92, 0.60];
  static const double _heading = 0.35;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loadingLabel,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppShimmer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(),
                  SizedBox(height: AppSpacing.s16),
                  _tiles(),
                  for (final line in _lines) ...[
                    SizedBox(height: AppSpacing.s16),
                    SkeletonBar(
                      fraction: line,
                      height: AppSizes.skeletonBarLine,
                      color: AppColors.skeletonSoft,
                    ),
                  ],
                  SizedBox(height: AppSpacing.s20),
                  _sectionHeader(),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.s16),
            // Its own shimmer and "Loading" are inside the excluded tree.
            const ProgrammeRowsSkeleton(rows: 2),
          ],
        ),
      ),
    );
  }

  Widget _header() => Row(
    children: [
      _Block(
        width: AppSizes.logoHeader,
        height: AppSizes.logoHeader,
        radius: AppRadii.fieldBorder,
        color: AppColors.line,
      ),
      SizedBox(width: AppSpacing.s12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBar(
              fraction: _name,
              height: AppSizes.skeletonBarHeading,
              color: AppColors.line,
            ),
            SizedBox(height: AppSpacing.s8),
            SkeletonBar(
              fraction: _place,
              height: AppSizes.skeletonBarLine,
              color: AppColors.skeletonSoft,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _tiles() => Row(
    children: [
      for (var i = 0; i < UniversityStatTiles.columns; i++) ...[
        if (i > 0) SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s10,
            ),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.line,
                width: AppStrokes.hairline,
              ),
              borderRadius: AppRadii.fieldBorder,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBar(
                  fraction: _tileLabel,
                  height: AppSizes.skeletonBarSmall,
                  color: AppColors.skeletonSoft,
                ),
                SizedBox(height: AppSpacing.s8),
                SkeletonBar(
                  fraction: _tileValue,
                  height: AppSizes.skeletonTrailingHeight,
                  color: AppColors.line,
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );

  Widget _sectionHeader() => Row(
    children: [
      Expanded(
        child: SkeletonBar(
          fraction: _heading,
          height: AppSizes.skeletonBarSection,
          color: AppColors.line,
        ),
      ),
      _Block(
        width: AppSizes.skeletonPillWidth,
        height: AppSizes.chipSm,
        radius: AppRadii.pillBorder,
        color: AppColors.skeletonSoft,
      ),
    ],
  );
}

/// A solid rounded block: the logo and the pill.
class _Block extends StatelessWidget {
  const _Block({
    required this.width,
    required this.height,
    required this.radius,
    required this.color,
  });

  final double width;
  final double height;
  final BorderRadius radius;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: radius),
    ),
  );
}
