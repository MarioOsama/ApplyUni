import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:flutter/widgets.dart';

/// Welcome's step dots (A.1): a long Raspberry dot for [step], short Line
/// Strong dots for the others, from the start side.
///
/// Screen readers hear "1 of 3" (002's `stepOfTotal`), not the dots.
class OnboardingDots extends StatelessWidget {
  /// Creates the dots for [step] of [total], both 1-based.
  const OnboardingDots({required this.step, required this.total, super.key})
    : assert(step >= 1 && step <= total, 'step must be within 1..total');

  /// The current step.
  final int step;

  /// The number of steps.
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.stepOfTotal(step, total),
      excludeSemantics: true,
      child: Row(
        spacing: AppSpacing.s6,
        children: [
          for (var i = 1; i <= total; i++)
            Container(
              width: i == step ? AppSizes.stepDotCurrent : AppSizes.stepDot,
              height: AppSizes.stepDot,
              decoration: BoxDecoration(
                color: i == step ? AppColors.raspberry : AppColors.lineStrong,
                borderRadius: AppRadii.pillBorder,
              ),
            ),
        ],
      ),
    );
  }
}
