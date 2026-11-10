import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/every_programme_link.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_row.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_rows_skeleton.dart';
import 'package:flutter/widgets.dart';

/// U.7's Programmes section (spec 005 US4, FR-016, research R8).
///
/// "Programmes" with the level selector, which opens the level sheet:
/// "All levels", then the visible levels. Under it, the placeholders while
/// it loads; the first programmes and "See every programme at this
/// university"; with none at the level, P.3's line and "Show all
/// programmes" (Maro, 2026-11-08); or the section's own offline or error
/// line with "Try again", under a header that stays.
class UniversityProgrammesSection extends StatelessWidget {
  /// Creates the section for [section].
  const UniversityProgrammesSection({
    required this.section,
    required this.levels,
    required this.onLevel,
    required this.onProgramme,
    required this.onSeeEvery,
    required this.onRetry,
    super.key,
  });

  /// The section's state.
  final ProgrammesSection section;

  /// The visible levels, for the sheet; empty until they load.
  final List<Level> levels;

  /// Called with the level picked in the sheet, null for every level.
  final ValueChanged<int?> onLevel;

  /// Opens the programme with this id (P.1).
  final ValueChanged<int> onProgramme;

  /// Opens P.2.
  final VoidCallback onSeeEvery;

  /// "Try again" on the section's offline or error line.
  final VoidCallback onRetry;

  /// How many placeholder rows U.14 draws.
  static const int placeholderRows = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    final level = _levelName(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.programmesLabel,
                  style: text.heading.copyWith(color: colors.textPrimary),
                ),
              ),
            ),
            SizedBox(width: AppSpacing.s12),
            // At the end edge, as U.7's header row spaces them.
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppDropdownButton(
                  label: level ?? l10n.levelAll,
                  semanticLabel: l10n.levelSelectorLabel(
                    level ?? l10n.levelAll,
                  ),
                  onPressed: () => unawaited(_pick(context)),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.s16),
        ..._body(context, level),
      ],
    );
  }

  List<Widget> _body(BuildContext context, String? level) {
    final l10n = context.l10n;
    return switch (section.status) {
      CatalogueStatus.success => [
        AppListCard(
          rows: [
            for (final programme in section.items)
              ProgrammeRow.withFee(
                context,
                programme,
                key: ValueKey('programme-${programme.id}'),
                onTap: () => onProgramme(programme.id),
              ),
          ],
        ),
        SizedBox(height: AppSpacing.s12),
        EveryProgrammeLink(onTap: onSeeEvery),
      ],
      CatalogueStatus.empty => [
        _Notice(
          message: l10n.programmesNoneAtLevelTitle(isolate(level ?? '')),
          action: l10n.programmesShowAll,
          onAction: () => onLevel(null),
        ),
      ],
      CatalogueStatus.offline => [
        _Notice(
          message: l10n.programmesOfflineBody,
          action: l10n.catalogueTryAgain,
          onAction: onRetry,
        ),
      ],
      CatalogueStatus.failure => [
        _Notice(
          message: l10n.programmesLoadErrorBody,
          action: l10n.catalogueTryAgain,
          onAction: onRetry,
        ),
      ],
      _ => [const ProgrammeRowsSkeleton(rows: placeholderRows)],
    };
  }

  // The level's name in the app's language. Before the levels arrive, a
  // level the section shows is named from its programmes (English).
  String? _levelName(BuildContext context) {
    final levelId = section.levelId;
    if (levelId == null) return null;
    final locale = Localizations.localeOf(context);
    for (final level in levels) {
      if (level.id == levelId) return CatalogueText.levelName(level, locale);
    }
    for (final programme in section.items) {
      if (programme.level.id == levelId) return programme.level.name;
    }
    return null;
  }

  Future<void> _pick(BuildContext context) async {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final picked = await showAppPickerSheet<_LevelChoice>(
      context,
      title: l10n.levelSheetTitle,
      items: [
        AppPickerItem(value: const _LevelChoice(null), label: l10n.levelAll),
        for (final level in levels)
          AppPickerItem(
            value: _LevelChoice(level.id),
            label: CatalogueText.levelName(level, locale),
          ),
      ],
      selected: _LevelChoice(section.levelId),
      closeLabel: l10n.actionClose,
    );
    // Null: the sheet was dismissed. "All levels" is a choice of its own.
    if (picked != null && picked.levelId != section.levelId) {
      onLevel(picked.levelId);
    }
  }
}

/// A level in the sheet: [levelId], or every level for null. A value of
/// its own, because the sheet answers null when it is dismissed.
@immutable
final class _LevelChoice {
  const _LevelChoice(this.levelId);

  final int? levelId;

  @override
  bool operator ==(Object other) =>
      other is _LevelChoice && other.levelId == levelId;

  @override
  int get hashCode => levelId.hashCode;
}

/// The section's line with one action: none at the level, offline or a
/// failed load.
class _Notice extends StatelessWidget {
  const _Notice({
    required this.message,
    required this.action,
    required this.onAction,
  });

  final String message;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: text.body.copyWith(color: colors.textPrimary)),
        SizedBox(height: AppSpacing.s8),
        AppButton.outline(label: action, onPressed: onAction),
      ],
    );
  }
}
