import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_images.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:flutter/widgets.dart';

/// P.6's body under its bar (spec 005 FR-022): "Applications open soon"
/// with its icon and body, "Your choice is kept" over the chosen
/// programme's card, and "Back to programme".
///
/// The card is a list row (Maro, 2026-11-09): the 40 logo, the programme
/// name, "{university} · {level}" and the row's navy check, where the
/// export draws a 44 logo and a green check.
class ApplyPlaceholderView extends StatelessWidget {
  /// Creates the body for [programme].
  const ApplyPlaceholderView({
    required this.programme,
    required this.university,
    required this.levels,
    required this.onBackToProgramme,
    super.key,
  });

  /// The chosen programme.
  final Programme programme;

  /// Its university from the catalogue's list, or null when the list
  /// doesn't have it (the card then has the logo placeholder).
  final University? university;

  /// The levels, to name the level in the app's language; empty until the
  /// overview arrives.
  final List<Level> levels;

  /// Goes back to the programme (P.1).
  final VoidCallback onBackToProgramme;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        top: AppSpacing.sectionGap + AppSpacing.s16,
        bottom: AppSpacing.sectionGap + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppEmptyState(
            icon: AppIcons.fileText,
            title: l10n.applySoonTitle,
            body: l10n.applySoonBody,
          ),
          SizedBox(height: AppSpacing.sectionGap + AppSpacing.s8),
          Text(
            l10n.applyChoiceKept,
            style: text.label.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: AppSpacing.s10),
          AppListCard(
            rows: [
              AppListRow(
                title: programme.name,
                leading: AppRowLeading.logo(
                  CatalogueImages.of(university?.logoUrl),
                  semanticLabel: CatalogueImages.logoLabel(
                    context,
                    university?.logoUrl,
                    university?.name ?? programme.university.name,
                  ),
                ),
                trailing: AppRowTrailing.check,
                // The programme's own university, whatever the link said.
                subtitleName: university?.name ?? programme.university.name,
                subtitle: _levelName(context),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sectionGap),
          AppButton.primary(
            label: l10n.applyBackToProgramme,
            onPressed: onBackToProgramme,
          ),
        ],
      ),
    );
  }

  String _levelName(BuildContext context) {
    for (final level in levels) {
      if (level.id == programme.level.id) {
        return CatalogueText.levelName(level, Localizations.localeOf(context));
      }
    }
    return programme.level.name;
  }
}
