import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_shadows.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Welcome's picture (A.1): the ApplyUni mark in a white circle on a Ghost
/// panel, with the location chip in the bottom start corner.
///
/// It fills the height its parent gives it. Its own height is the circle
/// with room above and below for the chip, so on a short screen the chip
/// never covers the mark.
class WelcomePicture extends StatelessWidget {
  /// Creates the picture.
  const WelcomePicture({super.key});

  /// The mark, from the design export (`applyuni-mark.png`).
  static const AssetImage mark = AssetImage(
    'assets/images/brand/applyuni_mark.png',
  );

  @override
  Widget build(BuildContext context) {
    final chipRoom = AppSizes.welcomeChip + AppSpacing.s14 * 2;
    return ClipRRect(
      // The design's 24, the same radius as `radius.sheet`.
      borderRadius: AppRadii.sheetBorder,
      child: ColoredBox(
        color: AppColors.ghost,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.symmetric(vertical: chipRoom),
              child: Center(
                child: Container(
                  width: AppSizes.welcomeMarkCircle,
                  height: AppSizes.welcomeMarkCircle,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.welcomeMark,
                  ),
                  // Decorative: the logo above already names the app.
                  child: ExcludeSemantics(
                    child: Image(
                      image: mark,
                      width: AppSizes.welcomeMark,
                      height: AppSizes.welcomeMark,
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: AppSpacing.s14,
              end: AppSpacing.s14,
              bottom: AppSpacing.s14,
              child: const Align(
                alignment: AlignmentDirectional.centerStart,
                child: _LocationChip(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The white chip with a map pin and "Kuala Lumpur · Malaysia".
class _LocationChip extends StatelessWidget {
  const _LocationChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: AppSizes.welcomeChip),
      padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.pillBorder,
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s6,
        children: [
          Icon(
            AppIcons.mapPin,
            size: AppIconSizes.inlineTiny,
            color: AppColors.navy,
          ),
          Flexible(
            child: Text(
              context.l10n.welcomeLocation,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.appText.tag.copyWith(color: AppColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}
