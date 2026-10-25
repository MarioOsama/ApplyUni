import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:flutter/material.dart';

// Split out of `app_university_card.dart` to keep that file within the size
// rule (tasks.md rule 5). Only `AppUniversityCard` uses it.

/// One Ghost stat cell of `AppUniversityCard.full` (C:UniversityCard): a
/// [label] over a [value].
///
/// The value is forced left to right, so a fee such as `7,000 USD` keeps
/// its order in Arabic (R8, contract rule 5).
class UniversityStatCell extends StatelessWidget {
  /// Creates a stat cell showing [label] over [value].
  const UniversityStatCell({
    required this.label,
    required this.value,
    super.key,
  });

  /// What the number is, for example "Fees from".
  final String label;

  /// The number, printed exactly as passed.
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s10,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.ghost,
        borderRadius: AppRadii.bubbleBorder,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Slate misses AA on Ghost (4.43:1), so the label uses Slate
          // Dark (FR-042, research R6).
          Text(
            label,
            style: text.meta.copyWith(color: colors.textSecondaryOnTint),
          ),
          Text(
            ltr(value),
            style: text.statValueSmall.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}
