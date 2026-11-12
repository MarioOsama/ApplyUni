import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_row.dart';
import 'package:flutter/widgets.dart';

/// F.1's content under the header: the saved programmes in one card, the
/// Compare button with two or more, and the account note.
///
/// It always scrolls, so a pull to refresh reaches it even when the list
/// is short.
class SavedListView extends StatelessWidget {
  /// Creates the list for [programmes].
  const SavedListView({
    required this.programmes,
    required this.pending,
    required this.onOpen,
    required this.onRemove,
    this.onCompare,
    super.key,
  });

  /// The fewest programmes Compare needs, and so the fewest that show it.
  static const int compareMinimum = 2;

  /// The saved programmes, newest first.
  final List<SavedProgramme> programmes;

  /// The programme ids with a write in flight: their hearts wait.
  final Set<int> pending;

  /// Opens a programme's details, by its id.
  final ValueChanged<int> onOpen;

  /// Removes a programme from the list, by its id.
  final ValueChanged<int> onRemove;

  /// Starts picking programmes to compare (F.2), or null while that isn't
  /// wired: the button then shows disabled.
  final VoidCallback? onCompare;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
          AppListCard(
            rows: [
              for (final programme in programmes)
                SavedRow(
                  key: ValueKey(programme.programmeId),
                  programme: programme,
                  onOpen: () => onOpen(programme.programmeId),
                  onRemove: pending.contains(programme.programmeId)
                      ? null
                      : () => onRemove(programme.programmeId),
                ),
            ],
          ),
          if (programmes.length >= compareMinimum)
            AppButton.outline(
              label: l10n.savedCompare,
              icon: AppIcons.columns3,
              onPressed: onCompare,
            ),
          AppBanner.info(body: l10n.savedAccountNote, icon: AppIcons.cloud),
        ],
      ),
    );
  }
}
