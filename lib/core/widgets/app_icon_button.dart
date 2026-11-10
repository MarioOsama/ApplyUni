import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

enum _AppIconButtonVariant { outlined, floating }

/// A round, icon-only button (C:Button `icon` and `floating`).
///
/// It is a separate widget from the labelled button because an icon alone
/// says nothing to a screen reader: [semanticLabel] is required, so every
/// use announces what the button does (FR-044).
///
/// - [AppIconButton.outlined]: a 56 circle with a navy outline, on a page.
/// - [AppIconButton.floating]: a 44 white circle for use over photos. It
///   still takes taps across [AppSizes.minTapTarget] (FR-041).
///
/// The glyph is navy at [AppIconSizes.rowLarge], the export's 22, unless a
/// floating button passes another `iconSize`. A
/// directional icon (one with `matchTextDirection`) mirrors in Arabic.
/// Pressed, focused and disabled (no [onPressed]) are derived by
/// `InteractiveSurface` (FR-051).
///
/// A toggle passes [selected] (spec 006): on, the outlined button turns
/// Raspberry on Blush (the saved heart, F.7) and the floating one Navy with
/// a white glyph (the compare button, C.4). Screen readers announce the
/// state; the caller also passes the [semanticLabel] for it ("Save" /
/// "Remove from Saved").
class AppIconButton extends StatelessWidget {
  /// A 56 circle with a navy outline and a navy [icon].
  const AppIconButton.outlined({
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.selected,
    super.key,
  }) : iconSize = null,
       _variant = _AppIconButtonVariant.outlined;

  /// A 44 white circle with a navy [icon], for use on photos. Its hit area
  /// is still [AppSizes.minTapTarget].
  ///
  /// [iconSize] defaults to [AppIconSizes.rowLarge]; the hero's share and
  /// save pass [AppIconSizes.row], as the export draws them.
  const AppIconButton.floating({
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.iconSize,
    this.selected,
    super.key,
  }) : _variant = _AppIconButtonVariant.floating;

  /// The glyph, usually an `AppIcons` constant.
  final IconData icon;

  /// What the button does, announced by screen readers. Pass a localized
  /// string, for example `context.l10n.actionBack`.
  final String semanticLabel;

  /// Called on tap. Null disables the button.
  final VoidCallback? onPressed;

  /// The glyph's size, or null for [AppIconSizes.rowLarge]. Only
  /// [AppIconButton.floating] takes one: the S:NavBar hero draws its share
  /// and save glyphs at 20 next to a 22 back glyph.
  final double? iconSize;

  /// Whether a toggle is on, or null for a button that isn't a toggle.
  final bool? selected;

  final _AppIconButtonVariant _variant;

  @override
  Widget build(BuildContext context) {
    final on = selected ?? false;
    final (dimension, decoration, glyphColor) = switch ((_variant, on)) {
      (_AppIconButtonVariant.outlined, false) => (
        AppSizes.iconButton,
        BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.navy, width: AppStrokes.outline),
        ),
        AppColors.navy,
      ),
      // F.7: the saved heart.
      (_AppIconButtonVariant.outlined, true) => (
        AppSizes.iconButton,
        BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.blush,
          border: Border.all(
            color: AppColors.raspberry,
            width: AppStrokes.outline,
          ),
        ),
        AppColors.raspberry,
      ),
      (_AppIconButtonVariant.floating, false) => (
        AppSizes.floatingButton,
        // The export draws no shadow or border: the photo behind gives the
        // contrast.
        const BoxDecoration(shape: BoxShape.circle, color: AppColors.white),
        AppColors.navy,
      ),
      // C.4: in the comparison.
      (_AppIconButtonVariant.floating, true) => (
        AppSizes.floatingButton,
        const BoxDecoration(shape: BoxShape.circle, color: AppColors.navy),
        AppColors.white,
      ),
    };

    return InteractiveSurface(
      shape: const CircleBorder(),
      onTap: onPressed,
      semanticLabel: semanticLabel,
      selected: selected,
      // The icon size is fixed rather than following the text scale, so the
      // circle is a fixed size too and can never overflow.
      child: SizedBox.square(
        dimension: dimension,
        child: DecoratedBox(
          decoration: decoration,
          child: Center(
            // No semantic label here: the surface announces [semanticLabel],
            // and a second one would be read twice.
            child: Icon(
              icon,
              size: iconSize ?? AppIconSizes.rowLarge,
              color: glyphColor,
            ),
          ),
        ),
      ),
    );
  }
}
