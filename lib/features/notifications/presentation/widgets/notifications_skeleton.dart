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

/// N.10: the Notifications list's placeholders while it loads, [rows] rows
/// each with a round bubble, a title bar and two text bars, under a shimmer.
///
/// Screen readers hear one "Notifications" label instead of the shapes.
class NotificationsSkeleton extends StatelessWidget {
  /// Creates the placeholders; N.10 draws four.
  const NotificationsSkeleton({this.rows = 4, super.key});

  /// How many rows to draw.
  final int rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      container: true,
      label: context.l10n.notificationsLabel,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsetsDirectional.only(top: AppSpacing.s8),
        child: AppShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows; i++) ...[
                // A hairline between rows, as the frame draws it.
                if (i > 0)
                  SizedBox(
                    height: AppStrokes.hairline,
                    child: const ColoredBox(color: AppColors.line),
                  ),
                _SkeletonRow(
                  strong: colors.shimmerBase,
                  soft: colors.shimmerHighlight,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.strong, required this.soft});

  final Color strong;
  final Color soft;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.screenMargin,
      vertical: AppSpacing.s14,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox.square(
          dimension: AppSizes.iconBubble,
          child: DecoratedBox(
            decoration: BoxDecoration(color: strong, shape: BoxShape.circle),
          ),
        ),
        SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _bar(
                AppSkeletonFractions.notificationTitle,
                AppSizes.skeletonBar,
                strong,
              ),
              SizedBox(height: AppSpacing.s6),
              _bar(
                AppSkeletonFractions.notificationLineLong,
                AppSizes.skeletonBarSmall,
                soft,
              ),
              SizedBox(height: AppSpacing.s6),
              _bar(
                AppSkeletonFractions.notificationLineShort,
                AppSizes.skeletonBarSmall,
                soft,
              ),
            ],
          ),
        ),
      ],
    ),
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
