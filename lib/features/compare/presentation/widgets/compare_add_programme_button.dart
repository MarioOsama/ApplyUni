import 'dart:math' as math;

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';

/// "Add a programme" under a comparison of two (C.3): a pill with a plus
/// that takes the student to Explore to find a third.
///
/// The outline is dashed, as C.3 draws it, with `dotted_border` (added in
/// spec 006, Maro 2026-11-12).
class CompareAddProgrammeButton extends StatelessWidget {
  /// Creates the button.
  const CompareAddProgrammeButton({required this.onPressed, super.key});

  /// Called on tap.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      onTap: onPressed,
      excludeSemantics: true,
      label: context.l10n.compareAddProgramme,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadii.pillBorder,
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStatePropertyAll(
            AppStateTokens.pressedOverlayOnLight,
          ),
          // The dashed line is painted ignoring pointers, so a tap on it
          // still reaches the InkWell.
          child: DottedBorder(
            options: RoundedRectDottedBorderOptions(
              radius: AppRadii.pill,
              color: AppColors.control,
              strokeWidth: AppStrokes.outline,
              dashPattern: AppStrokes.dashedOutline,
              // Half a stroke in, so the whole line stays inside the box.
              borderPadding: EdgeInsets.all(AppStrokes.outlineInset),
              padding: EdgeInsets.zero,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                // The frame's 52, never under the 48 target on a narrow
                // phone where the scaled 52 falls below it.
                minHeight: math.max(
                  AppSizes.buttonSecondaryHeight,
                  AppSizes.minTapTarget,
                ),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.s22,
                  vertical: AppSpacing.s8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      AppIcons.plus,
                      size: AppIconSizes.rowLarge,
                      color: AppColors.navy,
                    ),
                    SizedBox(width: AppSpacing.s8),
                    Flexible(
                      child: Text(
                        context.l10n.compareAddProgramme,
                        textAlign: TextAlign.center,
                        style: context.appText.buttonSecondary.copyWith(
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
