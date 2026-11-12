import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_remove_button.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_tap_area.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/short_university_name.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// The head of a programme's column (C.1): the university's logo and
/// short name, which open the programme, and a remove button at the
/// column's top end corner.
///
/// The remove button's hit area is 48 × 48 (CLAUDE.md §8) and runs from
/// the corner in, so it covers the logo's top end corner, as C.1 draws the
/// X beside it (Maro accepted this, 2026-11-12). It is in front: a tap in
/// that area removes the column, a tap on the rest of the logo or the name
/// opens the programme.
class CompareHeaderCell extends StatelessWidget {
  /// Creates the head of [programme]'s column.
  const CompareHeaderCell({
    required this.programme,
    required this.onOpen,
    required this.onRemove,
    super.key,
  });

  /// The compared programme.
  final ComparedProgramme programme;

  /// Opens the programme's details.
  final VoidCallback onOpen;

  /// Takes the programme out of the comparison.
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final logo = programme.logoUrl;
    final name = shortUniversityName(programme.programme.university.name);
    // A group of its own, so a screen reader reads a column's university
    // and its remove button together, then the next column's, instead of
    // all the X buttons first.
    return Semantics(
      container: true,
      child: Stack(
        // The head's height is set by its content; the tap area fills it.
        fit: StackFit.expand,
        children: [
          CompareTapArea(
            onTap: onOpen,
            semanticLabel: name,
            sortKey: const OrdinalSortKey(0),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.s6,
                vertical: AppSpacing.s12,
              ),
              child: Column(
                children: [
                  // The logo is named by the text under it.
                  AppLogoTile.column(
                    image: logo == null ? null : NetworkImage(logo.toString()),
                  ),
                  SizedBox(height: AppSpacing.s6),
                  Text(
                    isolate(name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context.appText.tag.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: CompareRemoveButton(
              label: l10n.compareRemove(
                ltr(programme.programme.name),
                isolate(programme.programme.university.name),
              ),
              onPressed: onRemove,
              cornerInset: AppSpacing.s6,
              sortKey: const OrdinalSortKey(1),
            ),
          ),
        ],
      ),
    );
  }
}
