import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_remove_button.dart';
import 'package:flutter/material.dart';

/// The comparison with fewer than two programmes (C.6): asks for another,
/// shows the one that is left (if any) and offers "Explore programmes" and,
/// for a signed-in student, "Open Saved".
///
/// [onOpenSaved] decides who gets the second button: the app layer passes
/// it for a signed-in student and null for a guest, whose Saved tab is a
/// sign-in prompt (FR-029). This view reads no session.
class CompareNeedsMoreView extends StatelessWidget {
  /// Creates the view. [remaining] holds the programme left, or nothing.
  const CompareNeedsMoreView({
    required this.remaining,
    required this.onExplore,
    required this.onOpen,
    required this.onRemove,
    this.onOpenSaved,
    super.key,
  });

  /// The programmes still in the comparison: none or one.
  final List<ComparedProgramme> remaining;

  /// "Explore programmes".
  final VoidCallback onExplore;

  /// "Open Saved", or null for a guest, which hides the button.
  final VoidCallback? onOpenSaved;

  /// Opens the programme with the given id.
  final ValueChanged<int> onOpen;

  /// Takes the programme with the given id out of the comparison.
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onOpenSaved = this.onOpenSaved;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: AppSpacing.sectionGap),
        AppEmptyState(
          icon: AppIcons.columns3,
          title: l10n.compareNeedsMoreTitle,
          body: l10n.compareNeedsMoreBody,
        ),
        SizedBox(height: AppSpacing.sectionGap),
        for (final entry in remaining) ...[
          _RemainingCard(
            entry: entry,
            onOpen: () => onOpen(entry.id),
            onRemove: () => onRemove(entry.id),
          ),
          SizedBox(height: AppSpacing.s16),
        ],
        AppButton.primary(
          label: l10n.compareExploreProgrammes,
          onPressed: onExplore,
        ),
        if (onOpenSaved != null) ...[
          SizedBox(height: AppSpacing.s10),
          AppButton.outline(
            label: l10n.compareOpenSaved,
            onPressed: onOpenSaved,
          ),
        ],
        SizedBox(height: AppSpacing.sectionGap),
      ],
    );
  }
}

// The programme that is left: a white card with its logo, name and
// university, and the X that takes it out too.
class _RemainingCard extends StatelessWidget {
  const _RemainingCard({
    required this.entry,
    required this.onOpen,
    required this.onRemove,
  });

  final ComparedProgramme entry;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final programme = entry.programme;
    final logo = entry.logoUrl;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.fieldBorder,
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: AppListRow(
              title: programme.name,
              subtitleName: programme.university.name,
              leading: AppRowLeading.logo(
                logo == null ? null : NetworkImage(logo.toString()),
                semanticLabel: logo == null
                    ? null
                    : l10n.universityLogoLabel(
                        isolate(programme.university.name),
                      ),
              ),
              trailing: AppRowTrailing.none,
              onTap: onOpen,
            ),
          ),
          CompareRemoveButton(
            label: l10n.compareRemove(
              ltr(programme.name),
              isolate(programme.university.name),
            ),
            onPressed: onRemove,
            iconSize: AppIconSizes.inline,
          ),
        ],
      ),
    );
  }
}
