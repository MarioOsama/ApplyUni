import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/content_text.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

enum _AppChipVariant { md, sm, tag, tagNeutral }

/// A chip (C:Chip, FR-017): a selectable filter pill, or a small
/// non-interactive tag.
///
/// - [AppChip.md] (40) and [AppChip.sm] (36) are filters. Selected is a
///   navy pill with white bold text; unselected is a lineStrong hairline
///   pill with navy text, filled white on md and transparent on sm, as the
///   export draws them. The hairline is about 1.3:1 against the page, a
///   non-text contrast deviation Maro accepted (FR-040).
/// - [AppChip.tag] (blush / raspberryDeep) and [AppChip.tagNeutral]
///   (ghost / navy) label programme metadata and take no taps.
///
/// The label stays on one line and ends in an ellipsis under a narrow
/// width. The design heights are minimums, so a large text scale grows the
/// chip instead of clipping it (research R4). Pressed, focused and disabled
/// (no `onSelected`) are derived by `InteractiveSurface` (FR-051), which
/// also gives the 40 and 36 pills a 48 hit area (FR-041).
class AppChip extends StatelessWidget {
  /// A 40-tall filter chip. Tapping it calls [onSelected] with the opposite
  /// of [selected]; null disables it.
  const AppChip.md({
    required this.label,
    required this.selected,
    this.onSelected,
    super.key,
  }) : _variant = _AppChipVariant.md;

  /// A 36-tall filter chip, used inside headers. Tapping it calls
  /// [onSelected] with the opposite of [selected]; null disables it.
  const AppChip.sm({
    required this.label,
    required this.selected,
    this.onSelected,
    super.key,
  }) : _variant = _AppChipVariant.sm;

  /// A non-interactive blush tag with raspberryDeep text.
  const AppChip.tag({required this.label, super.key})
    : _variant = _AppChipVariant.tag,
      selected = false,
      onSelected = null;

  /// A non-interactive ghost tag with navy text.
  const AppChip.tagNeutral({required this.label, super.key})
    : _variant = _AppChipVariant.tagNeutral,
      selected = false,
      onSelected = null;

  /// The text, shown on one line. It usually comes from `context.l10n` or
  /// the API.
  final String label;

  /// Whether a filter chip is selected. Always false on tags.
  final bool selected;

  /// Called with the new selected state when a filter chip is tapped (as
  /// Material's `FilterChip` does). Null disables the chip; tags never have
  /// one.
  final ValueChanged<bool>? onSelected;

  final _AppChipVariant _variant;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return switch (_variant) {
      _AppChipVariant.md => _filter(
        minHeight: AppSizes.chipMd,
        paddingX: AppSpacing.s18,
        style: selected ? text.chipMdSelected : text.chipMd,
        unselectedFill: AppColors.white,
      ),
      _AppChipVariant.sm => _filter(
        minHeight: AppSizes.chipSm,
        paddingX: AppSpacing.s16,
        style: selected ? text.chipSmSelected : text.chipSm,
        // The in-header chip sits on its header's colour, so it has no fill.
        unselectedFill: null,
      ),
      _AppChipVariant.tag => _tag(
        background: AppColors.blush,
        style: text.tag.copyWith(color: AppColors.raspberryDeep),
      ),
      _AppChipVariant.tagNeutral => _tag(
        background: AppColors.ghost,
        style: text.tagNeutral.copyWith(color: AppColors.navy),
      ),
    };
  }

  Widget _filter({
    required double minHeight,
    required double paddingX,
    required TextStyle style,
    required Color? unselectedFill,
  }) {
    final onSelected = this.onSelected;
    return InteractiveSurface(
      shape: AppRadii.pillShape,
      onTap: onSelected == null ? null : () => onSelected(!selected),
      // Navy is a filled surface: a navy overlay on it would not show.
      filled: selected,
      selected: selected,
      child: _box(
        minHeight: minHeight,
        paddingX: paddingX,
        style: style.copyWith(
          color: selected ? AppColors.white : AppColors.navy,
        ),
        // The hairline is drawn inside the box, like the export's
        // border-box, and the padding is the same in both states, so the
        // hairline never shifts the label when a chip is toggled.
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : unselectedFill,
          borderRadius: AppRadii.pillBorder,
          border: selected
              ? null
              : Border.all(
                  color: AppColors.lineStrong,
                  width: AppStrokes.hairline,
                ),
        ),
      ),
    );
  }

  Widget _tag({required Color background, required TextStyle style}) {
    return _box(
      minHeight: AppSizes.tagHeight,
      paddingX: AppSpacing.s12,
      style: style,
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadii.tagBorder,
      ),
    );
  }

  Widget _box({
    required double minHeight,
    required double paddingX,
    required TextStyle style,
    required BoxDecoration decoration,
  }) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: DecoratedBox(
        decoration: decoration,
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: paddingX),
          // `min` keeps the chip as wide as its label; the Flexible label
          // then takes only the width that is left and ellipsizes there.
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: ContentText(
                  label,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
