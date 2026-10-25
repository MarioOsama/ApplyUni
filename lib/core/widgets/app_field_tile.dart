import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// A study-field tile: an icon bubble above the field's name, opening that
/// field's programmes (C:FieldTile, FR-023).
///
/// A white card with a Line hairline border, the icon in a Raspberry Deep
/// glyph on a Blush rounded square, and the label below it. Like the
/// export's block element, it fills the width its parent allows (its
/// content width when that width is unbounded), so it sits in a grid
/// cell. The label wraps rather than being cut off.
///
/// With [onTap], pressed and focused are derived by `InteractiveSurface`
/// (FR-051). Without it the tile is plain content: not dimmed, not
/// announced as disabled (contract rule 3). Either way a screen reader
/// reads the label alone: the bubble is decorative.
class AppFieldTile extends StatelessWidget {
  /// Creates a field tile showing [icon] above [label].
  const AppFieldTile({
    required this.label,
    required this.icon,
    this.onTap,
    super.key,
  });

  /// The field's name, from the caller (the catalogue or `context.l10n`).
  final String label;

  /// The field's glyph, usually an `AppIcons` constant.
  final IconData icon;

  /// Called when the tile is tapped, or null for a tile that isn't
  /// tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    // A Container, not a DecoratedBox, so the padding starts inside the
    // border as in the export's CSS box.
    final tile = Container(
      padding: EdgeInsetsDirectional.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
        borderRadius: AppRadii.cardBorder,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBubble(
            icon: icon,
            size: AppSizes.fieldTileBubble,
            iconSize: AppIconSizes.bubble,
            background: AppColors.blush,
            // Raspberry Deep on Blush is 5.51:1 (research R6).
            iconColor: AppColors.raspberryDeep,
            borderRadius: AppRadii.bubbleBorder,
          ),
          SizedBox(height: AppSpacing.s10),
          Text(
            label,
            style: context.appText.fieldTileLabel.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
    final onTap = this.onTap;
    return FillWidth(
      child: onTap == null
          // Still one item for a screen reader, but with no tap action and
          // no enabled state, so it isn't announced as disabled.
          ? Semantics(container: true, child: tile)
          : InteractiveSurface(
              onTap: onTap,
              shape: RoundedRectangleBorder(borderRadius: AppRadii.cardBorder),
              // It opens a page, so it is announced like a list row, not a
              // button.
              button: false,
              child: tile,
            ),
    );
  }
}
