import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// The globe pill that switches the app's language on Welcome, and on Sign
/// in when it is the first screen (A.1, A.10).
///
/// [label] names the language it switches **to**, in that language
/// ("العربية" in English, "English" in Arabic), as the design shows it.
/// Screen readers hear "Switch language" followed by [label].
///
/// It is drawn `chipSm` tall, with the hit area raised to
/// `AppSizes.minTapTarget` by [InteractiveSurface] (FR-041).
class AppLanguagePill extends StatelessWidget {
  /// Creates the pill.
  const AppLanguagePill({required this.label, required this.onTap, super.key});

  /// The target language's own name.
  final String label;

  /// Switches the language.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InteractiveSurface(
      shape: AppRadii.pillShape,
      onTap: onTap,
      semanticLabel: context.l10n.switchLanguageLabel,
      child: Container(
        constraints: BoxConstraints(minHeight: AppSizes.chipSm),
        padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s14),
        decoration: BoxDecoration(
          borderRadius: AppRadii.pillBorder,
          border: Border.all(
            color: AppColors.lineStrong,
            width: AppStrokes.hairline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.globe,
              size: AppIconSizes.inlineSmall,
              color: AppColors.navy,
            ),
            SizedBox(width: AppSpacing.s6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appText.navAction.copyWith(
                  color: AppColors.navy,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
