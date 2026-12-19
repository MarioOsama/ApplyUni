import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// A bold Raspberry Deep text link that opens another screen: "Forgot
/// password?" on Sign in (A.5) and "Sign in" on Create account (A.3).
///
/// The link is 15 / 700 text with the tap area raised to
/// `AppSizes.minTapTarget` by [InteractiveSurface] (FR-041); pressed and
/// focus states come from it too. Raspberry Deep on White is 5.9:1, so it
/// passes AA as text. Unlike `AppButton.text` (navy), it reads as a link.
class AppTextLink extends StatelessWidget {
  /// Creates the link showing [label], announced as [semanticLabel] when
  /// given.
  const AppTextLink({
    required this.label,
    required this.onTap,
    this.semanticLabel,
    super.key,
  });

  /// The visible text, which is also what screen readers hear unless
  /// [semanticLabel] is set.
  final String label;

  /// What screen readers hear instead of [label], for a short label that
  /// needs its context: Explore's two "See all {n}" links say what they
  /// open (spec 005 FR-041).
  final String? semanticLabel;

  /// Follows the link. Null disables it: dimmed and announced as disabled,
  /// as while Review sends (spec 006 AP.10).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InteractiveSurface(
      shape: RoundedRectangleBorder(borderRadius: AppRadii.tagBorder),
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s2),
        // With a semantic label, the visible text isn't read after it.
        child: ExcludeSemantics(
          excluding: semanticLabel != null,
          child: Text(
            label,
            style: context.appText.rowTitle.copyWith(
              color: AppColors.raspberryDeep,
            ),
          ),
        ),
      ),
    );
  }
}
