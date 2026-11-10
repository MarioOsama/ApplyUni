import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/services/field_grouping.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/about_section.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_images.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/every_programme_link.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/fee_card.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_tiles.dart';
import 'package:flutter/widgets.dart';

/// P.1 / P.10's parts under the hero, in the export's order (spec 005
/// FR-020, R10): the university, the level and field tags, the name, the
/// fee card, the tiles, "About this programme", the counsellor note and
/// "See every programme at this university".
///
/// The fee card, the tiles and the About section are each left out when
/// the catalogue has nothing for them; the rest always shows.
class ProgrammeDetailsContent extends StatelessWidget {
  /// Creates the parts for [programme].
  const ProgrammeDetailsContent({
    required this.programme,
    required this.university,
    required this.levels,
    required this.fields,
    required this.onUniversity,
    required this.onSeeEvery,
    super.key,
  });

  /// The programme.
  final Programme programme;

  /// Its university from the catalogue's list, or null when the list
  /// doesn't have it (the header then shows the name only).
  final University? university;

  /// The levels, to name the level tag in the app's language; empty until
  /// the overview arrives.
  final List<Level> levels;

  /// The fields, to name the field tag; empty until the overview arrives.
  final List<Field> fields;

  /// Opens the university (U.7). Only a listed university calls it.
  final VoidCallback onUniversity;

  /// Opens every programme at the university (P.2).
  final VoidCallback onSeeEvery;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    final description = programme.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(context),
        SizedBox(height: AppSpacing.s16),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            AppChip.tag(label: _levelName(context)),
            AppChip.tagNeutral(label: _fieldName()),
          ],
        ),
        SizedBox(height: AppSpacing.s16),
        Semantics(
          header: true,
          child: Text(
            isolate(programme.name),
            style: text.titleL.copyWith(color: colors.textPrimary),
          ),
        ),
        if (FeeCard.shows(programme)) ...[
          SizedBox(height: AppSpacing.s16),
          FeeCard(programme: programme),
        ],
        if (ProgrammeTiles.shows(programme)) ...[
          SizedBox(height: AppSpacing.s16),
          ProgrammeTiles(programme: programme),
        ],
        if (description != null && AboutSection.shows(description)) ...[
          SizedBox(height: AppSpacing.sectionGap),
          AboutSection(description: description),
        ],
        SizedBox(height: AppSpacing.sectionGap),
        AppBanner.tint(
          icon: AppIcons.badgeCheck,
          title: l10n.programmeCounsellorTitle,
          body: l10n.programmeCounsellorBody,
        ),
        SizedBox(height: AppSpacing.s16),
        EveryProgrammeLink(onTap: onSeeEvery),
      ],
    );
  }

  // A listed university: its logo and place, and it opens U.7. An
  // unlisted one: the programme's own university name only (R10).
  Widget _header(BuildContext context) {
    final university = this.university;
    if (university == null) {
      return AppUniversityHeader(
        name: isolate(programme.university.name),
        logo: null,
      );
    }
    final place = university.location ?? university.country;
    return AppUniversityHeader(
      name: isolate(university.name),
      logo: CatalogueImages.of(university.logoUrl),
      logoLabel: CatalogueImages.logoLabel(
        context,
        university.logoUrl,
        university.name,
      ),
      place: place == null ? null : isolate(place),
      onTap: onUniversity,
    );
  }

  // The overview's level, in the app's language; before it arrives, the
  // English name the programme carries.
  String _levelName(BuildContext context) {
    for (final level in levels) {
      if (level.id == programme.level.id) {
        return CatalogueText.levelName(level, Localizations.localeOf(context));
      }
    }
    return programme.level.name;
  }

  // The field the department belongs to; before the overview arrives, the
  // department's own name as a field would read it.
  String _fieldName() =>
      FieldGrouping.byAnyDepartmentId(
        fields,
        programme.departmentId,
      )?.displayName ??
      FieldGrouping.displayName(programme.departmentName);
}
