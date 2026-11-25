import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// The compact navy "Retry" pill of a failed `AppFileRow` (D.5).
///
/// Smaller than `AppButton.navy` (a 36 pill, not a 56 one), as the frame
/// draws it inside a row; its hit area is still 48 tall. A screen reader
/// hears [semanticLabel] (which names the file) instead of the short text.
class FileRowRetryPill extends StatelessWidget {
  /// Draws the pill with [label]; [onPressed] runs on tap.
  const FileRowRetryPill({
    required this.label,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  });

  /// The text, such as "Retry".
  final String label;

  /// What a screen reader announces, such as "Retry uploading passport.pdf".
  final String semanticLabel;

  /// Called on tap.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InteractiveSurface(
      shape: AppRadii.pillShape,
      filled: true,
      onTap: onPressed,
      semanticLabel: semanticLabel,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.chipSm),
        child: DecoratedBox(
          decoration: const ShapeDecoration(
            color: AppColors.navy,
            shape: AppRadii.pillShape,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s6,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              // The surface's label replaces the text for screen readers.
              child: ExcludeSemantics(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.appText.buttonText.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
