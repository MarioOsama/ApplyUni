import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:flutter/widgets.dart';

/// F.2's content under the header: the hint and the saved programmes as
/// checkbox rows, to tick the two or three to compare.
///
/// The hearts are gone, as F.2 draws. Once [limit] programmes are ticked,
/// the rows still unticked turn disabled (dimmed, announced as disabled, as
/// AP.4 draws the universities past its limit), so a fourth tick is
/// something a screen reader hears, not a silent tap. Unticking one frees
/// them again. With [enabled] false (the hand-off is running) every row
/// ignores taps but keeps its look, so the list does not jump.
///
/// It always scrolls, so a pull to refresh reaches it.
class SavedPickList extends StatelessWidget {
  /// Creates the list for [programmes], with [picked] ticked.
  const SavedPickList({
    required this.programmes,
    required this.picked,
    required this.limit,
    required this.onToggle,
    this.enabled = true,
    super.key,
  });

  /// The saved programmes, newest first.
  final List<SavedProgramme> programmes;

  /// The ticked programmes' ids.
  final List<int> picked;

  /// How many can be ticked at most.
  final int limit;

  /// A tick or untick on a row, by the programme's id.
  final ValueChanged<int> onToggle;

  /// Whether a tap on a row does anything.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final atLimit = picked.length >= limit;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenMargin,
        AppSpacing.s16,
        AppSpacing.screenMargin,
        AppSpacing.sectionGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          Text(
            l10n.savedPickHint,
            style: context.appText.bodyNote.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          AppListCard(
            rows: [
              for (final programme in programmes)
                _row(context, programme, atLimit: atLimit),
            ],
          ),
        ],
      ),
    );
  }

  AppCheckboxRow _row(
    BuildContext context,
    SavedProgramme programme, {
    required bool atLimit,
  }) {
    final l10n = context.l10n;
    final id = programme.programmeId;
    final ticked = picked.contains(id);
    final fee = programme.fee;
    final logo = programme.universityLogoUrl;
    final university = isolate(programme.universityName);
    return AppCheckboxRow(
      key: ValueKey(id),
      checked: ticked,
      // Past the limit only the ticked rows can change.
      onChanged: atLimit && !ticked ? null : (_) => _toggle(id),
      title: programme.name,
      // The same line F.1's row shows.
      subtitle: fee == null
          ? university
          : '$university · ${l10n.programmeFeePerYear(ltr(fee))}',
      leading: AppRowLeading.logo(
        logo == null ? null : NetworkImage(logo.toString()),
        semanticLabel: logo == null
            ? null
            : l10n.universityLogoLabel(isolate(programme.universityName)),
      ),
    );
  }

  void _toggle(int id) {
    if (enabled) onToggle(id);
  }
}
