import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/app_logo_tile.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// The university a programme belongs to, at the top of its details (P.1;
/// spec 005, Maro 2026-11-09): the 48 logo tile, the name in `bodyStrong`
/// and, under it, where the university is.
///
/// With [onTap] the whole header opens the university: a slate chevron at
/// the end edge says so, and it gets the derived pressed overlay and focus
/// ring. Without it (a university the catalogue doesn't list) there is no
/// chevron and nothing to tap.
///
/// The texts are shown as given: the caller isolates a name whose script
/// may differ from the app's language. A null [place] is left out. Screen
/// readers read the name and the place, and the logo as [logoLabel] when
/// one is given.
class AppUniversityHeader extends StatelessWidget {
  /// Creates the header for the university called [name].
  const AppUniversityHeader({
    required this.name,
    required this.logo,
    this.logoLabel,
    this.place,
    this.onTap,
    super.key,
  });

  /// The university's name.
  final String name;

  /// The logo, or null for the tile's placeholder.
  final ImageProvider? logo;

  /// What a screen reader announces for the logo, or null to leave it out.
  final String? logoLabel;

  /// Where the university is, or null.
  final String? place;

  /// Opens the university, or null when it can't be opened.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final place = this.place;
    final onTap = this.onTap;
    final header = Row(
      children: [
        AppLogoTile.compact(image: logo, semanticLabel: logoLabel),
        SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: text.bodyStrong.copyWith(color: colors.textPrimary),
              ),
              if (place != null)
                Text(
                  place,
                  style: text.label.copyWith(
                    fontWeight: AppFontWeights.regular,
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        if (onTap != null) ...[
          SizedBox(width: AppSpacing.s8),
          Icon(
            AppIcons.chevronRight,
            size: AppIconSizes.row,
            color: colors.textSecondary,
          ),
        ],
      ],
    );
    if (onTap == null) return header;
    return InteractiveSurface(
      shape: RoundedRectangleBorder(borderRadius: AppRadii.fieldBorder),
      onTap: onTap,
      // It opens a page, as a card does: not announced as a button.
      button: false,
      child: header,
    );
  }
}
