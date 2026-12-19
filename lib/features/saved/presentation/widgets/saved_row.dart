import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:flutter/widgets.dart';

/// A saved programme in F.1's list card: the university's logo, the
/// programme's name, "{university} · {fee} / year" and a heart that removes
/// it.
///
/// The row opens the programme with [onOpen]; the heart is a separate
/// control with its own label, so a screen reader reads the row's texts as
/// one item and the heart as its own button. With no fee the second line is
/// the university alone. It sits in an `AppListCard`, which hands it the
/// divider.
class SavedRow extends StatelessWidget implements AppListCardRow {
  /// Creates the row for [programme].
  ///
  /// A null [onRemove] disables the heart, while a write for the programme
  /// is in flight.
  const SavedRow({
    required this.programme,
    required this.onOpen,
    required this.onRemove,
    this.divider = false,
    super.key,
  });

  /// The saved programme.
  final SavedProgramme programme;

  /// Opens the programme's details.
  final VoidCallback onOpen;

  /// Removes the programme from the list, or null to disable the heart.
  final VoidCallback? onRemove;

  /// Whether a Line hairline runs across the top of the row.
  final bool divider;

  /// A copy with [divider] replaced: how `AppListCard` adds its dividers.
  @override
  SavedRow copyWith({bool? divider}) => SavedRow(
    key: key,
    programme: programme,
    onOpen: onOpen,
    onRemove: onRemove,
    divider: divider ?? this.divider,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fee = programme.fee;
    final logo = programme.universityLogoUrl;
    return DecoratedBox(
      // Across the heart too, which the inner row's own divider would miss.
      decoration: BoxDecoration(
        border: divider
            ? Border(
                top: BorderSide(
                  color: AppColors.line,
                  width: AppStrokes.hairline,
                ),
              )
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: AppListRow(
              title: programme.name,
              subtitleName: programme.universityName,
              subtitle: fee == null ? null : l10n.programmeFeePerYear(ltr(fee)),
              leading: AppRowLeading.logo(
                logo == null ? null : NetworkImage(logo.toString()),
                semanticLabel: logo == null
                    ? null
                    : l10n.universityLogoLabel(
                        isolate(programme.universityName),
                      ),
              ),
              trailing: AppRowTrailing.none,
              onTap: onOpen,
            ),
          ),
          AppBareIconButton(
            icon: AppIcons.heart,
            color: AppColors.raspberry,
            label: l10n.savedHeartRemove(ltr(programme.name)),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
