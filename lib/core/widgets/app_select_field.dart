import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/src/field_box_style.dart';
import 'package:apply_uni_app/core/widgets/src/field_message.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// A field that shows a choice and opens a picker when tapped: the label
/// above a field box holding the chosen [value] and a chevron at the end
/// (spec 006, the application form's Country; no Claude Design frame, drawn
/// from the field tokens with Maro's approval, CLAUDE.md §8).
///
/// It looks like the text field beside it (`AppTextField`): the same label,
/// box, error fill and message line, but the box is one tap target of at
/// least 48 × 48. An empty [value] leaves the box empty. Screen readers hear
/// the label, then the value, as one button; an [errorText] is announced as
/// it appears.
class AppSelectField extends StatelessWidget {
  /// Creates a select field labelled [label].
  ///
  /// The texts are shown as passed; they usually come from `context.l10n`.
  const AppSelectField({
    required this.label,
    required this.onTap,
    this.value,
    this.errorText,
    this.focusNode,
    super.key,
  });

  /// The label above the box, and the button's screen-reader label.
  final String label;

  /// The current choice, or null for none.
  final String? value;

  /// Opens the picker.
  final VoidCallback onTap;

  /// The error message. Non-null puts the field in its error state.
  final String? errorText;

  /// The node a caller can focus to bring the field into view, or null.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;
    final errorText = this.errorText;
    final hasError = errorText != null;
    final value = this.value;
    final shape = RoundedRectangleBorder(borderRadius: AppRadii.fieldBorder);

    final box = Container(
      constraints: BoxConstraints(minHeight: fieldMinHeight),
      padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s16),
      decoration: BoxDecoration(
        color: hasError ? colors.errorSurface : AppColors.white,
        borderRadius: AppRadii.fieldBorder,
        border: Border.all(
          color: hasError ? colors.errorBorder : AppColors.lineStrong,
          width: hasError ? AppStrokes.error : AppStrokes.hairline,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value ?? '',
              style: text.input.copyWith(color: colors.textPrimary),
            ),
          ),
          SizedBox(width: AppSpacing.s8),
          // Decorative: the surface already says it is a button. Points to
          // the end edge, so it mirrors in Arabic.
          Icon(
            AppIcons.chevronRight,
            size: AppIconSizes.inlineSmall,
            color: colors.textSecondary,
          ),
        ],
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          // Read once, as the button's label.
          child: Text(
            label,
            style: text.caption.copyWith(
              // As C:TextField: bold on error; Slate Dark on Ghost.
              fontWeight: hasError
                  ? AppFontWeights.bold
                  : AppFontWeights.semiBold,
              color: hasError ? colors.error : colors.textSecondaryOnTint,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.s4),
        Focus(
          focusNode: focusNode,
          // The surface takes keyboard focus itself; this node only lets
          // a caller scroll the field into view.
          canRequestFocus: focusNode != null,
          skipTraversal: true,
          child: InteractiveSurface(
            shape: shape,
            onTap: onTap,
            semanticLabel: label,
            child: box,
          ),
        ),
        if (hasError) ...[
          SizedBox(height: AppSpacing.s4),
          FieldMessage(errorText: errorText),
        ],
      ],
    );
  }
}
