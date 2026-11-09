import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_university_card.dart';
import 'package:flutter/material.dart';

/// The body of the field results (U.2; spec 005 US3, FR-013): the count
/// line, then one card per university, in the universities list's order.
///
/// The count line draws the number of universities in bold and the rest
/// plain, "**15 universities** offer a Diploma in this field", or "offer
/// programmes in this field" with every level. It always scrolls, so the
/// page's pull to refresh works however short the list is, and it keeps
/// its scroll while a university or programme is open over it.
class FieldResultsList extends StatelessWidget {
  /// Lists [results] at [levelName] (null: every level).
  const FieldResultsList({
    required this.results,
    required this.levelName,
    required this.expanded,
    required this.onUniversity,
    required this.onProgramme,
    required this.onExpand,
    super.key,
  });

  /// The field's universities and their programmes.
  final FieldResults results;

  /// The chosen level's name in the app's language, or null.
  final String? levelName;

  /// The universities whose cards show every programme.
  final Set<int> expanded;

  /// Opens the university with this id (U.7).
  final ValueChanged<int> onUniversity;

  /// Opens the programme with this id (P.1).
  final ValueChanged<int> onProgramme;

  /// Shows every programme of the university with this id.
  final ValueChanged<int> onExpand;

  @override
  Widget build(BuildContext context) {
    final groups = results.groups;
    return ListView.separated(
      key: const PageStorageKey<String>('field-results'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenMargin,
        AppSpacing.s16,
        AppSpacing.screenMargin,
        AppSpacing.sectionGap,
      ),
      itemCount: groups.length + 1,
      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.s12),
      itemBuilder: (context, index) {
        if (index == 0) return _countLine(context);
        final group = groups[index - 1];
        final id = group.university.id;
        return FieldUniversityCard(
          key: ValueKey('field-university-$id'),
          group: group,
          expanded: expanded.contains(id),
          levelName: levelName,
          onUniversity: () => onUniversity(id),
          onProgramme: onProgramme,
          onExpand: () => onExpand(id),
        );
      },
    );
  }

  Widget _countLine(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final count = results.universityCount;
    final levelName = this.levelName;
    final rest = levelName == null
        ? l10n.fieldOfferAny(count)
        : l10n.fieldOfferLevel(count, isolate(levelName));
    final style = context.appText.label.copyWith(
      fontWeight: AppFontWeights.regular,
      color: colors.textSecondary,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: l10n.universitiesCount(count),
            style: style.copyWith(
              fontWeight: AppFontWeights.bold,
              color: colors.textPrimary,
            ),
          ),
          TextSpan(text: ' $rest'),
        ],
      ),
      style: style,
    );
  }
}
