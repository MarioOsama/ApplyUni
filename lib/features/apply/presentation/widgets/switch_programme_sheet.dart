import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/entities/switch_preview.dart';
import 'package:flutter/material.dart';

/// Opens "Switch to {programme}?" (AP.2; spec 006 US3, FR-008) over the
/// whole screen: what [current] is for, how many of its universities don't
/// offer the new programme, and each one Kept or Removed.
///
/// Returns `true` for "Switch programme", `false` for "Keep {programme}"
/// and null when the sheet is dismissed. It changes nothing itself.
///
/// The university the new programme was opened at, when [preview] adds it,
/// isn't listed: no frame or string draws it, and Pick universities shows
/// it ticked right after the switch.
Future<bool?> showSwitchProgrammeSheet(
  BuildContext context, {
  required Selection current,
  required SwitchPreview preview,
}) {
  final l10n = context.l10n;
  final currentName = ltr(current.subject.name);
  final newName = ltr(preview.newSubject.name);
  return showAppConfirmSheet(
    context,
    icon: AppIcons.repeat,
    title: l10n.applySwitchTitle(newName),
    body:
        '${l10n.applySwitchCurrent(current.count, currentName)} '
        '${l10n.applySwitchRemoved(preview.removed.length, newName)}',
    emphasis: currentName,
    details: SwitchProgrammeRows(current: current, preview: preview),
    confirmLabel: l10n.applySwitchConfirm,
    cancelLabel: l10n.applySwitchKeep(currentName),
  );
}

/// AP.2's list: each university of [current], in the order picked, tagged
/// Kept or Removed as [preview] says. Removed names are muted.
class SwitchProgrammeRows extends StatelessWidget {
  /// Creates the list.
  const SwitchProgrammeRows({
    required this.current,
    required this.preview,
    super.key,
  });

  /// The selection as it is.
  final Selection current;

  /// What switching would do to it.
  final SwitchPreview preview;

  @override
  Widget build(BuildContext context) {
    final kept = {for (final o in preview.kept) o.universityId};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, offering) in current.universities.indexed)
          _SwitchRow(
            key: ValueKey(offering.universityId),
            offering: offering,
            kept: kept.contains(offering.universityId),
            divider: i > 0,
          ),
      ],
    );
  }
}

// One university: its logo, its name and the Kept or Removed tag, read as
// one item ("APU, Kept").
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.offering,
    required this.kept,
    required this.divider,
    super.key,
  });

  final Offering offering;
  final bool kept;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final logo = offering.logoUrl;
    return MergeSemantics(
      child: Container(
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
        padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s10),
        child: Row(
          children: [
            AppLogoTile.bar(
              image: logo == null ? null : NetworkImage(logo.toString()),
            ),
            SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Text(
                isolate(offering.universityName),
                style: context.appText.rowTitle.copyWith(
                  color: kept ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.s8),
            _Tag(
              label: kept ? l10n.applySwitchKept : l10n.applySwitchRemovedTag,
              kept: kept,
            ),
          ],
        ),
      ),
    );
  }
}

// "Kept" in Success on Success Tint, "Removed" in Raspberry Deep on Blush:
// the small badge's size, as AP.2 draws both.
class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.kept});

  final String label;
  final bool kept;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (background, foreground) = kept
        ? (colors.successSurface, colors.success)
        : (colors.statusRose.background, colors.statusRose.foreground);
    return ConstrainedBox(
      // A minimum, so a large text scale grows the tag instead of cutting it.
      constraints: BoxConstraints(minHeight: AppSizes.badgeSmallHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadii.badgeSmallBorder,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s8),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              style: context.appText.badgeSmall.copyWith(color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}
