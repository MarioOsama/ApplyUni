import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/src/content_text.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/widgets.dart';

/// A pill showing the current choice and a chevron-down, which opens a
/// picker: U.7's level selector ("Diploma ▾"), drawn in the U.7 export
/// (spec 005; CLAUDE.md §8 "dropdown").
///
/// It is 36 tall with a Line Strong hairline, the label in bold navy, and
/// takes taps across at least 48 × 48 (FR-041). [semanticLabel] replaces
/// the visible label for screen readers ("Programme level: Diploma"), so
/// the choice isn't read twice. Pressed and focused come from the shared
/// surface; a null [onPressed] disables it.
class AppDropdownButton extends StatelessWidget {
  /// Creates the button showing [label].
  const AppDropdownButton({
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    super.key,
  });

  /// The current choice.
  final String label;

  /// Opens the picker. Null disables the button.
  final VoidCallback? onPressed;

  /// What a screen reader says instead of [label], or null for [label].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final style = context.appText.label.copyWith(
      fontWeight: AppFontWeights.bold,
      color: AppColors.navy,
    );
    final semanticLabel = this.semanticLabel;
    final box = ConstrainedBox(
      constraints: BoxConstraints(minHeight: AppSizes.chipSm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadii.pillBorder,
          border: Border.all(
            color: AppColors.lineStrong,
            width: AppStrokes.hairline,
          ),
        ),
        child: Padding(
          // The export pads 14 before the label and 12 after the chevron.
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.s14,
            end: AppSpacing.s12,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: ContentText(label, style: style, maxLines: 1)),
              SizedBox(width: AppSpacing.s4),
              Icon(
                AppIcons.chevronDown,
                size: AppIconSizes.inlineSmall,
                color: AppColors.navy,
              ),
            ],
          ),
        ),
      ),
    );
    return InteractiveSurface(
      shape: AppRadii.pillShape,
      onTap: onPressed,
      semanticLabel: semanticLabel ?? label,
      child: ExcludeSemantics(child: box),
    );
  }
}
