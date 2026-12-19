import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// A white card row with a label and a switch at the end (spec 006, C.1's
/// "Only show differences").
///
/// The whole row toggles, and a screen reader reads it as one switch with
/// its label. It mirrors in Arabic: the switch sits at the start there.
class AppSwitchRow extends StatelessWidget {
  /// Creates a row labelled [label], on when [value].
  const AppSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// The row's text. It wraps rather than being cut.
  final String label;

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardBorder,
          side: BorderSide(color: AppColors.line, width: AppStrokes.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // The design shows no ripple; the switch's own motion is the
          // feedback.
          splashFactory: NoSplash.splashFactory,
          onTap: () => onChanged(!value),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.rowPaddingX,
              end: AppSpacing.s8,
              top: AppSpacing.s4,
              bottom: AppSpacing.s4,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(label, style: context.appText.rowTitle),
                ),
                SizedBox(width: AppSpacing.s12),
                Switch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
