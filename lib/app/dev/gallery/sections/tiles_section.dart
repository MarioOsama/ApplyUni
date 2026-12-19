import 'package:apply_uni_app/app/dev/gallery/gallery_samples.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Tiles" section.
class TilesSection extends StatelessWidget {
  /// Creates the section.
  const TilesSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Tiles';

  static const List<AppUniversityStat> _stats = [
    (label: 'Fee', value: GallerySamples.fee),
    (label: 'Intake', value: 'September'),
    (label: 'Duration', value: '3 years'),
  ];

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: sectionTitle,
      children: [
        GallerySpecimen(
          label: 'AppUniversityCard.full',
          child: AppUniversityCard.full(
            name: GallerySamples.universityName,
            country: GallerySamples.cityCountry,
            stats: _stats,
            photo: GallerySamples.logoImage,
            logo: GallerySamples.logoImage,
            onTap: () {},
          ),
        ),
        GallerySpecimen(
          label: 'full, failed photo and logo',
          child: AppUniversityCard.full(
            name: GallerySamples.mixedScriptName,
            country: GallerySamples.cityCountry,
            stats: _stats,
            photo: GallerySamples.brokenImage,
            logo: GallerySamples.brokenImage,
            onTap: () {},
          ),
        ),
        GallerySpecimen(
          label: 'full, missing photo, long name',
          child: AppUniversityCard.full(
            name: GallerySamples.longEnglishLabel,
            country: GallerySamples.cityCountry,
            stats: _stats,
            onTap: () {},
          ),
        ),
        // Spec 005: a value the catalogue doesn't send is left out
        // (FR-003), and the stat grid keeps its three columns.
        GallerySpecimen(
          label: 'full, no country, one stat',
          child: AppUniversityCard.full(
            name: GallerySamples.universityName,
            stats: [_stats.last],
            onTap: () {},
          ),
        ),
        GallerySpecimen(
          label: 'full, no stats',
          child: AppUniversityCard.full(
            name: GallerySamples.universityName,
            country: GallerySamples.cityCountry,
            stats: const [],
            onTap: () {},
          ),
        ),
        GallerySpecimen(
          label: 'AppUniversityCard.compact',
          child: Wrap(
            spacing: AppSpacing.s12,
            runSpacing: AppSpacing.s12,
            children: [
              AppUniversityCard.compact(
                name: GallerySamples.universityName,
                fee: GallerySamples.fee,
                photo: GallerySamples.logoImage,
                logo: GallerySamples.logoImage,
                onTap: () {},
              ),
              AppUniversityCard.compact(
                name: GallerySamples.mixedScriptName,
                fee: GallerySamples.fee,
                photo: GallerySamples.brokenImage,
                logo: GallerySamples.brokenImage,
                onTap: () {},
              ),
              AppUniversityCard.compact(
                name: GallerySamples.longEnglishLabel,
                fee: GallerySamples.fee,
                onTap: () {},
              ),
              AppUniversityCard.compact(
                name: GallerySamples.universityName,
                onTap: () {},
              ),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'AppFieldTile',
          child: AppFieldTile(
            label: 'Country of study',
            icon: AppIcons.globe,
            onTap: () {},
          ),
        ),
        GallerySpecimen(
          label: 'AppFieldTile, long label',
          child: AppFieldTile(
            label: GallerySamples.longEnglishLabel,
            icon: AppIcons.graduationCap,
            onTap: () {},
          ),
        ),
        // Spec 005: U.7's header logo and P.2's bar logo (Maro 2026-11-08),
        // and P.1's header logo (2026-11-09), all on the placeholder here.
        GallerySpecimen(
          label: 'AppLogoTile.header, .compact, .column and .bar',
          child: Row(
            children: [
              const AppLogoTile.header(image: null),
              SizedBox(width: AppSpacing.s16),
              const AppLogoTile.compact(image: null),
              SizedBox(width: AppSpacing.s16),
              // C.1's comparison column head (spec 006, Maro 2026-11-12).
              const AppLogoTile.column(image: null),
              SizedBox(width: AppSpacing.s16),
              const AppLogoTile.bar(image: null),
            ],
          ),
        ),
        // Spec 005 (Maro 2026-11-09): P.1's header, a listed university
        // (chevron, opens U.7) over an unlisted one (name only).
        GallerySpecimen(
          label: 'AppUniversityHeader (listed, unlisted)',
          child: Column(
            children: [
              AppUniversityHeader(
                name: 'Asia Pacific University',
                logo: null,
                place: 'Kuala Lumpur, Malaysia',
                onTap: () {},
              ),
              SizedBox(height: AppSpacing.s16),
              const AppUniversityHeader(
                name: 'Unlisted University',
                logo: null,
              ),
            ],
          ),
        ),
        const GallerySpecimen(
          label: 'AppStatTile.outline',
          child: AppStatTile.outline(label: 'Duration', value: '3 years'),
        ),
        const GallerySpecimen(
          label: 'AppStatTile.detail',
          child: AppStatTile.detail(
            label: 'Intake',
            value: 'September 2026',
            icon: AppIcons.calendar,
          ),
        ),
        const GallerySpecimen(
          label: 'AppStatTile.fee',
          child: AppStatTile.fee(
            label: 'Tuition fee',
            value: GallerySamples.fee,
            note: 'per year',
          ),
        ),
        // Spec 005 (Maro 2026-11-09): P.1's scholarship line.
        const GallerySpecimen(
          label: 'AppStatTile.fee, highlight (P.1 scholarship)',
          child: AppStatTile.fee(
            label: 'Tuition per year',
            value: GallerySamples.fee,
            highlight: r'10% discount, $2,350 after discount per year.',
            note: 'As published by the university.',
          ),
        ),
        const GallerySpecimen(
          label: 'AppStatTile.fee, no note',
          child: AppStatTile.fee(
            label: 'Tuition fee',
            value: GallerySamples.fee,
          ),
        ),
      ],
    );
  }
}
