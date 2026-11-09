import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/skeleton_bar.dart';
import 'package:flutter/widgets.dart';

/// P.5's placeholders under the hero, while the programme loads (spec 005
/// US5): the logo and name, two tags, two lines of title, the fee card and
/// two tiles.
///
/// The page draws the hero above it and the bar's placeholder below.
/// Screen readers hear one "Loading".
class ProgrammeDetailsSkeleton extends StatelessWidget {
  /// Creates the placeholders.
  const ProgrammeDetailsSkeleton({super.key});

  // P.5's bar widths, as shares of the width they are given.
  static const double _name = 0.45;
  static const double _place = 0.25;
  static const double _levelTag = 0.2;
  static const double _fieldTag = 0.38;
  static const List<double> _title = [0.85, 0.55];
  static const double _feeLabel = 0.35;
  static const double _feeFigure = 0.4;
  static const double _feeNote = 0.8;
  static const double _tileLabel = 0.45;
  static const double _tileValue = 0.65;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loadingLabel,
      child: ExcludeSemantics(
        child: AppShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s16,
            children: [
              _header(),
              _tags(),
              for (final line in _title)
                SkeletonBar(
                  fraction: line,
                  height: AppSizes.skeletonBarName,
                  color: AppColors.line,
                ),
              _feeCard(),
              _tiles(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() => Row(
    children: [
      _Block(
        width: AppSizes.logoProgramme,
        height: AppSizes.logoProgramme,
        radius: BorderRadius.all(AppRadii.logoProgramme),
        color: AppColors.line,
      ),
      SizedBox(width: AppSpacing.s12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBar(
              fraction: _name,
              height: AppSizes.skeletonBarTitle,
              color: AppColors.line,
            ),
            SizedBox(height: AppSpacing.s8),
            SkeletonBar(
              fraction: _place,
              height: AppSizes.skeletonBarSmall,
              color: AppColors.skeletonSoft,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _tags() => Row(
    children: [
      Expanded(
        flex: (_levelTag * 100).round(),
        child: _Block(
          height: AppSizes.tagHeight,
          radius: AppRadii.pillBorder,
          color: AppColors.line,
        ),
      ),
      SizedBox(width: AppSpacing.s6),
      Expanded(
        flex: (_fieldTag * 100).round(),
        child: _Block(
          height: AppSizes.tagHeight,
          radius: AppRadii.pillBorder,
          color: AppColors.skeletonSoft,
        ),
      ),
      Spacer(flex: ((1 - _levelTag - _fieldTag) * 100).round()),
    ],
  );

  Widget _feeCard() => Container(
    padding: EdgeInsetsDirectional.all(AppSpacing.s16),
    decoration: BoxDecoration(
      color: AppColors.ghost,
      border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
      borderRadius: AppRadii.cardBorder,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkeletonBar(
          fraction: _feeLabel,
          height: AppSizes.skeletonBarSmall,
          color: AppColors.line,
        ),
        SizedBox(height: AppSpacing.s10),
        SkeletonBar(
          fraction: _feeFigure,
          height: AppSizes.skeletonBarFigure,
          color: AppColors.line,
        ),
        SizedBox(height: AppSpacing.s10),
        SkeletonBar(
          fraction: _feeNote,
          height: AppSizes.skeletonBarSmall,
          color: AppColors.skeletonSoft,
        ),
        SizedBox(height: AppSpacing.s12),
      ],
    ),
  );

  Widget _tiles() => Row(
    spacing: AppSpacing.s10,
    children: [
      for (var i = 0; i < 2; i++)
        Expanded(
          child: Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.s14,
              vertical: AppSpacing.s12,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(
                color: AppColors.line,
                width: AppStrokes.hairline,
              ),
              borderRadius: AppRadii.fieldBorder,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonBar(
                  fraction: _tileLabel,
                  height: AppSizes.skeletonBarSmall,
                  color: AppColors.line,
                ),
                SizedBox(height: AppSpacing.s8),
                SkeletonBar(
                  fraction: _tileValue,
                  height: AppSizes.skeletonBarTitle,
                  color: AppColors.line,
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

/// A solid rounded block: the logo and the tags.
class _Block extends StatelessWidget {
  const _Block({
    required this.height,
    required this.radius,
    required this.color,
    this.width,
  });

  final double? width;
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
