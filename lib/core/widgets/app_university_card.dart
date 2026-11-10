import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/src/logo_tile.dart';
import 'package:apply_uni_app/core/widgets/src/university_card_parts.dart';
import 'package:flutter/material.dart';

/// One fact in the full card's stat grid, for example
/// `(label: 'Fees from', value: '7000')`.
typedef AppUniversityStat = ({String label, String value});

/// A university in a list or carousel (C:UniversityCard, FR-022).
///
/// - [AppUniversityCard.full]: a search result. The photo, then the logo,
///   name and country with a chevron, then three stat cells.
/// - [AppUniversityCard.compact]: a 250-wide Explore carousel card. The
///   photo, then the logo, name and "From {fee} / year".
///
/// Both are white cards with a Line hairline border. The name is
/// bidi-isolated, since a catalogue name can be in either script (R8).
/// A value the catalogue doesn't send is left out, never shown empty
/// (spec 005 FR-003): no country line, no fee line, fewer stat cells.
/// Titles and values wrap rather than being cut off. A missing, loading or
/// failed photo or logo shows a placeholder of the same size, so the card
/// never changes size (spec edge case, R9). Logos are fitted whole
/// (contain), as the export draws them; photos fill their box (cover).
///
/// With [onTap], pressed and focused are derived by `InteractiveSurface`
/// (FR-051). Without it the card is plain content: not dimmed, not
/// announced as disabled (contract rule 3). Either way a screen reader
/// reads the card as one item: its text, with the photo and logo as
/// [photoLabel] and [logoLabel] when given (spec 005, FR-039). Without
/// labels they are decorative, as is the chevron (002 FR-044).
class AppUniversityCard extends StatelessWidget {
  /// The search-result card: [name], the [country] line, and up to three
  /// [stats] (in the export: fees from, students, programmes).
  ///
  /// A null [country] leaves its line out. The stats keep the export's
  /// three equal columns from the start edge, so with fewer than three the
  /// end columns stay empty, and with none the row is left out.
  ///
  /// It fills the width its parent allows, which must be bounded (a list,
  /// not a horizontal scroller). Stat values are printed exactly as passed
  /// and always left to right, so a fee keeps its order in Arabic (R8).
  const AppUniversityCard.full({
    required this.name,
    required List<AppUniversityStat> this.stats,
    this.country,
    this.photo,
    this.logo,
    this.photoLabel,
    this.logoLabel,
    this.onTap,
    super.key,
  }) : fee = null,
       _compact = false;

  /// The 250-wide carousel card: [name] over the localized
  /// "From {fee} / year", or the name alone when [fee] is null.
  ///
  /// [fee] is the raw amount, printed exactly as passed (for example
  /// `7000` or `$7,000`). The card forces it left to right, so it keeps
  /// its order inside the Arabic sentence (R8, contract rule 5).
  const AppUniversityCard.compact({
    required this.name,
    this.fee,
    this.photo,
    this.logo,
    this.photoLabel,
    this.logoLabel,
    this.onTap,
    super.key,
  }) : country = null,
       stats = null,
       _compact = true;

  /// The university's name, as the catalogue sends it.
  final String name;

  /// The line under the name on [AppUniversityCard.full] (the country or
  /// the location), or null for none.
  final String? country;

  /// Up to three stat cells; set only by [AppUniversityCard.full].
  final List<AppUniversityStat>? stats;

  /// The lowest yearly fee on [AppUniversityCard.compact], as the
  /// catalogue sends it, or null for no fee line.
  final String? fee;

  /// The campus photo, or null for the placeholder.
  final ImageProvider? photo;

  /// The university's logo, or null for the placeholder.
  final ImageProvider? logo;

  /// What a screen reader announces for [photo], or null to leave it out.
  final String? photoLabel;

  /// What a screen reader announces for [logo], or null to leave it out.
  final String? logoLabel;

  /// Called when the card is tapped, or null for a card that isn't
  /// tappable.
  final VoidCallback? onTap;

  final bool _compact;

  @override
  Widget build(BuildContext context) {
    final stats = this.stats;
    // The grid is three equal columns; more would not be the designed
    // card.
    assert(
      stats == null || stats.length <= 3,
      'AppUniversityCard.full takes at most three stats, got '
      '${stats.length}.',
    );
    final radius = _compact ? AppRadii.cardBorder : AppRadii.cardLargeBorder;
    final box = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: radius,
      ),
      // In front, so the photo, clipped to the card's corners, never
      // covers the hairline.
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
        borderRadius: radius,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppImage(
            image: photo,
            width: double.infinity,
            height: _compact ? AppSizes.photoCompact : AppSizes.photoFull,
            // The card's clip rounds the top corners.
            borderRadius: BorderRadius.zero,
            semanticLabel: photoLabel,
          ),
          if (_compact) _compactBody(context) else _fullBody(context),
        ],
      ),
    );
    final onTap = this.onTap;
    final card = onTap == null
        // Still one item for a screen reader, but with no tap action and
        // no enabled state, so it isn't announced as disabled.
        ? Semantics(container: true, child: box)
        : InteractiveSurface(
            onTap: onTap,
            shape: RoundedRectangleBorder(borderRadius: radius),
            // It opens the university's page, like a list row.
            button: false,
            // The box clips inside the surface, never around it, so the
            // focus ring drawn outside the card stays visible.
            child: box,
          );
    if (_compact) {
      return SizedBox(width: AppSizes.cardCompactWidth, child: card);
    }
    return FillWidth(child: card);
  }

  /// The isolated name in [nameStyle] over [line] in slate caption (left
  /// out when null), taking the row's remaining width.
  Widget _nameBlock(BuildContext context, TextStyle nameStyle, String? line) {
    final colors = context.appColors;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isolate(name),
            style: nameStyle.copyWith(color: colors.textPrimary),
          ),
          if (line != null)
            Text(
              line,
              style: context.appText.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _compactBody(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s10,
      ),
      child: Row(
        children: [
          LogoTile(
            image: logo,
            semanticLabel: logoLabel,
            size: AppSizes.logoCompact,
            radius: AppRadii.tag,
          ),
          SizedBox(width: AppSpacing.s10),
          _nameBlock(
            context,
            context.appText.rowTitle,
            switch (fee) {
              final fee? => context.l10n.universityFeeLine(ltr(fee)),
              null => null,
            },
          ),
        ],
      ),
    );
  }

  Widget _fullBody(BuildContext context) {
    final colors = context.appColors;
    final stats = this.stats ?? const <AppUniversityStat>[];
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s16,
        AppSpacing.s12,
        AppSpacing.s16,
        AppSpacing.s14,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              LogoTile(
                image: logo,
                semanticLabel: logoLabel,
                size: AppSizes.logoFull,
                radius: AppRadii.logo,
              ),
              SizedBox(width: AppSpacing.s12),
              _nameBlock(context, context.appText.cardName, country),
              SizedBox(width: AppSpacing.s12),
              // Decorative and mirrored in Arabic (matchTextDirection).
              Icon(
                AppIcons.chevronRight,
                size: AppIconSizes.row,
                color: colors.textSecondary,
              ),
            ],
          ),
          if (stats.isNotEmpty) ...[
            SizedBox(height: AppSpacing.s12),
            // Equal-height cells, as the export's CSS grid stretches them.
            // Always three columns, so a cell keeps its width when the
            // catalogue leaves a stat out.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: i < stats.length
                          ? UniversityStatCell(
                              label: stats[i].label,
                              value: stats[i].value,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
