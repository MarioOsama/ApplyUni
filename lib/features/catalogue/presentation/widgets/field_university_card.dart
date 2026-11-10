import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_images.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_row.dart';
import 'package:flutter/widgets.dart';

/// One university's card on the field results (U.2; spec 005 US3,
/// FR-013): the university, its first two programmes in the field, then
/// "+ {n} more", which shows the rest in the card.
///
/// The header shows the logo, the name, where the university is and a
/// chevron, and opens the university. A university missing from the
/// universities list (R10) shows its name only, with no chevron, and
/// doesn't open: there is nothing to open (FR-003).
class FieldUniversityCard extends StatelessWidget {
  /// Creates the card for [group].
  ///
  /// [levelName] is the chosen level's name in the app's language, for
  /// "+ {n} more {level} programmes"; null when every level shows.
  const FieldUniversityCard({
    required this.group,
    required this.expanded,
    required this.levelName,
    required this.onUniversity,
    required this.onProgramme,
    required this.onExpand,
    super.key,
  });

  /// The university and its programmes in the field.
  final UniversityProgrammes group;

  /// Whether every programme shows, after "+ {n} more" was tapped.
  final bool expanded;

  /// The chosen level's name, or null for every level.
  final String? levelName;

  /// Opens the university (U.7). Not called for an unlisted one.
  final VoidCallback onUniversity;

  /// Opens the programme with this id (P.1).
  final ValueChanged<int> onProgramme;

  /// Shows every programme in the card.
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final listed = group.listed;
    final programmes = expanded ? group.programmes : group.preview;
    final more = expanded ? 0 : group.moreCount;
    final levelName = this.levelName;
    return AppListCard(
      rows: [
        if (listed == null)
          AppListRow(
            key: const ValueKey('university-header'),
            title: group.university.name,
            leading: const AppRowLeading.logo(null),
            trailing: AppRowTrailing.none,
          )
        else
          AppListRow(
            key: const ValueKey('university-header'),
            title: listed.name,
            leading: AppRowLeading.logo(
              CatalogueImages.of(listed.logoUrl),
              semanticLabel: CatalogueImages.logoLabel(
                context,
                listed.logoUrl,
                listed.name,
              ),
            ),
            subtitleName: listed.location ?? listed.country,
            trailing: AppRowTrailing.chevron,
            onTap: onUniversity,
          ),
        for (final programme in programmes)
          ProgrammeRow.of(
            context,
            programme,
            key: ValueKey('programme-${programme.id}'),
            onTap: () => onProgramme(programme.id),
          ),
        if (more > 0)
          AppListRow(
            key: const ValueKey('more'),
            title: levelName == null
                ? l10n.fieldMoreAny(more)
                : l10n.fieldMoreAtLevel(more, isolate(levelName)),
            leading: AppRowLeading.none,
            trailing: AppRowTrailing.none,
            accent: true,
            onTap: onExpand,
          ),
      ],
    );
  }
}
