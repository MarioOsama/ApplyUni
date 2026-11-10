import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_images.dart';
import 'package:flutter/material.dart';

/// Explore's universities (U.1): the "Universities" heading with
/// "See all {count}", over a horizontal row of the first universities in
/// catalogue order (spec 005 US1).
///
/// Every card is `AppUniversityCard.compact`, as the frame draws them
/// (Maro, 2026-11-07): photo, logo, name, and "From {fee} / year" when the
/// university has a fee. The catalogue has no ranking, so the first ones
/// are simply the first sent. The row runs to the screen edges and starts
/// at the start edge, so it scrolls from the right in Arabic.
class UniversitiesCarousel extends StatelessWidget {
  /// Creates the carousel over [universities], all of them in catalogue
  /// order; it shows the first [maxCards].
  const UniversitiesCarousel({
    required this.universities,
    required this.onSeeAll,
    required this.onUniversity,
    super.key,
  });

  /// How many cards the row shows; "See all" opens the rest.
  static const int maxCards = 10;

  /// Every university, in catalogue order.
  final List<University> universities;

  /// Opens the Universities list (U.4).
  final VoidCallback onSeeAll;

  /// Opens the university with this id (U.7).
  final ValueChanged<int> onUniversity;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = universities.take(maxCards).toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.screenMargin,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.universitiesTitle,
                    style: context.appText.heading.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.s12),
              AppTextLink(
                label: l10n.exploreSeeAll(universities.length),
                // Explore has two "See all" links: say what this one opens.
                semanticLabel: l10n.exploreSeeAllUniversitiesLabel(
                  universities.length,
                ),
                onTap: onSeeAll,
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.s12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.screenMargin,
          ),
          // The cards keep their own heights; the row is as tall as the
          // tallest, so a two-line name doesn't clip.
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, university) in shown.indexed) ...[
                  if (i > 0) SizedBox(width: AppSpacing.s12),
                  AppUniversityCard.compact(
                    key: ValueKey('carousel-${university.id}'),
                    name: university.name,
                    fee: university.feeFrom,
                    photo: CatalogueImages.of(university.photoUrl),
                    logo: CatalogueImages.of(university.logoUrl),
                    photoLabel: CatalogueImages.photoLabel(
                      context,
                      university.photoUrl,
                      university.name,
                    ),
                    logoLabel: CatalogueImages.logoLabel(
                      context,
                      university.logoUrl,
                      university.name,
                    ),
                    onTap: () => onUniversity(university.id),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
