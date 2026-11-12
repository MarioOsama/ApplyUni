import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:flutter/material.dart';

/// The Raspberry heart at the end of a Saved row: a tap removes the
/// programme (F.1; spec 006 US7 #2).
///
/// It takes taps across [AppSizes.minTapTarget] and is announced as one
/// button named [label]. Without [onPressed] (a write for the programme is
/// in flight) it is dimmed and announced as disabled.
///
/// The design system's icon buttons draw a navy glyph on a circle; F.1
/// draws the bare Raspberry heart, so this feature draws it with the same
/// flat pressed overlay.
class SavedRemoveHeart extends StatelessWidget {
  /// Creates the heart; [label] is what a screen reader announces.
  const SavedRemoveHeart({
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// What the heart does, for screen readers.
  final String label;

  /// Called on tap, or null to disable the heart.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      // Its own Material, so the pressed overlay paints above the card's
      // white instead of under it.
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStatePropertyAll(
            AppStateTokens.pressedOverlayOnLight,
          ),
          child: SizedBox.square(
            dimension: AppSizes.minTapTarget,
            child: Center(
              child: Icon(
                AppIcons.heart,
                size: AppIconSizes.rowLarge,
                color: enabled
                    ? AppColors.raspberry
                    : AppColors.raspberry.withValues(
                        alpha: AppStateTokens.disabledOpacity,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
