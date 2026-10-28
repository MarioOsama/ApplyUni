import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// How it works' card of the four steps of applying (A.2), each with its
/// number in a circle: Raspberry Deep for the first, which the student
/// starts with, Ghost for the others.
///
/// The export draws the first circle Raspberry, but white 15 px text on it
/// is 4.12:1, under AA's 4.5; Raspberry Deep passes, as for 002's white
/// text (spec 003, T071).
///
/// The rows are read, not tapped, like Account created's card.
class HowItWorksSteps extends StatelessWidget {
  /// Creates the card.
  const HowItWorksSteps({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = [
      (l10n.howItWorksStep1Title, l10n.howItWorksStep1Body),
      (l10n.howItWorksStep2Title, l10n.howItWorksStep2Body),
      (l10n.howItWorksStep3Title, l10n.howItWorksStep3Body),
      (l10n.howItWorksStep4Title, l10n.howItWorksStep4Body),
    ];
    return AppCard(
      large: true,
      padding: EdgeInsetsDirectional.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (title, body)) in steps.indexed)
            _StepRow(number: index + 1, title: title, body: body),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.title,
    required this.body,
  });

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final first = number == 1;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: first
            ? null
            : Border(
                top: BorderSide(
                  color: AppColors.line,
                  width: AppStrokes.hairline,
                ),
              ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s14,
        ),
        // One item for a screen reader: the number, the title, its line.
        child: MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s14,
            children: [
              Container(
                width: AppSizes.stepNumber,
                height: AppSizes.stepNumber,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: first ? AppColors.raspberryDeep : AppColors.ghost,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  // Western digits in both languages (002).
                  '$number',
                  style: text.rowTitle.copyWith(
                    fontWeight: AppFontWeights.extraBold,
                    color: first ? AppColors.white : AppColors.navy,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.bodyStrong.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      body,
                      style: text.bodyNote.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
