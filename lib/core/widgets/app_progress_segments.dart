import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// A row of 2 to 5 segments showing how far an application has got, with a
/// label and a localized "step of total" count below it
/// (C:ProgressSegments, FR-024).
///
/// Filled segments take the plumage colours in order, so the bar matches
/// the tracker timeline's step colours. It is one of the two components
/// FR-003 lets use them.
class AppProgressSegments extends StatelessWidget {
  /// Creates the segments for [step] of [total].
  ///
  /// [total] must be 2 to 5, the range the design draws. [step] is clamped
  /// to 0…[total] rather than asserted, because it usually comes from
  /// server data and an out-of-range status should still render (spec edge
  /// case "Out-of-range tracker values").
  const AppProgressSegments({
    required this.step,
    required this.total,
    required this.label,
    super.key,
  }) : assert(
         total >= minTotal && total <= maxTotal,
         'total must be $minTotal to $maxTotal',
       );

  /// The fewest segments the design draws.
  static const int minTotal = 2;

  /// The most segments the design draws, one per plumage colour.
  static const int maxTotal = 5;

  /// The number of completed steps; clamped to 0…[total].
  final int step;

  /// The number of segments, 2 to 5.
  final int total;

  /// The current stage, shown under the segments (caller-localized).
  final String label;

  @override
  Widget build(BuildContext context) {
    final clampedStep = step.clamp(0, total);
    final plumage = context.appColors.plumage;
    final text = context.appText;
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: AppSizes.progressSegment,
            child: Row(
              // An empty DecoratedBox takes its smallest height, so the
              // segments must be stretched to the bar's height.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < total; i++) ...[
                  if (i > 0) SizedBox(width: AppSpacing.s4),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: i < clampedStep
                            ? plumage[i % plumage.length]
                            : AppColors.line,
                        borderRadius: AppRadii.pillBorder,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: AppSpacing.s10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: text.message.copyWith(color: AppColors.navy),
                ),
              ),
              SizedBox(width: AppSpacing.s8),
              // The design hosts the bar on white cards, so plain Slate
              // passes AA here (R6).
              Text(
                context.l10n.stepOfTotal(clampedStep, total),
                style: text.caption.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
