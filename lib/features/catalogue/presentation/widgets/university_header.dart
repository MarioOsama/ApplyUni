import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_images.dart';
import 'package:flutter/widgets.dart';

/// U.7's header under the photo: the logo, the name and where the
/// university is (spec 005 US4).
///
/// The name is isolated, so a mixed-script name ("جامعة APU") keeps its
/// own direction in both languages. The place is the location, or the
/// country without one, and is left out with neither (FR-003). P.2 shows
/// the same university in its back bar (`AppAppBar.back` with a logo).
class UniversityHeader extends StatelessWidget {
  /// Creates the header for [university].
  const UniversityHeader({required this.university, super.key});

  /// The university.
  final University university;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final place = university.location ?? university.country;
    return Row(
      children: [
        AppLogoTile.header(
          image: CatalogueImages.of(university.logoUrl),
          semanticLabel: CatalogueImages.logoLabel(
            context,
            university.logoUrl,
            university.name,
          ),
        ),
        SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  isolate(university.name),
                  style: text.title.copyWith(color: colors.textPrimary),
                ),
              ),
              if (place != null)
                Text(
                  isolate(place),
                  style: text.label.copyWith(
                    fontWeight: AppFontWeights.regular,
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
