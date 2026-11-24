import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_list_card_row.dart';
import 'package:apply_uni_app/core/widgets/app_list_row_parts.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/src/list_card_position.dart';
import 'package:apply_uni_app/core/widgets/src/list_row_body.dart';
import 'package:apply_uni_app/core/widgets/src/list_row_slot.dart';
import 'package:flutter/material.dart';

/// A list row the student ticks: a square checkbox, an optional logo, the
/// title over an optional subtitle, and an optional tag at the end (spec
/// 006: Pick universities AP.3 / AP.4, Saved's compare mode F.2).
///
/// - The whole row toggles: a tap calls [onChanged] with the opposite of
///   [checked]. With [onChanged] null the row is disabled, as AP.4 draws
///   the universities past the limit: dimmed, its empty box filled grey,
///   unfocusable and announced as disabled.
/// - A screen reader reads it as one checkbox: its checked state, then the
///   title, subtitle and tag.
/// - [title] is bidi-isolated (a university name of either script); the
///   [subtitle] is shown as given, so callers isolate the names in it.
/// - It sits in an `AppListCard` like an `AppListRow`, which adds the
///   dividers and corners, or stands alone on white.
class AppCheckboxRow extends StatelessWidget implements AppListCardRow {
  /// Creates a row showing [title], ticked when [checked].
  const AppCheckboxRow({
    required this.checked,
    required this.onChanged,
    required this.title,
    this.subtitle,
    this.leading = AppRowLeading.none,
    this.tag,
    this.divider = false,
    super.key,
  });

  /// Whether the box is ticked.
  final bool checked;

  /// Called with the new state on a tap, or null to disable the row.
  final ValueChanged<bool>? onChanged;

  /// The row's name, in `rowTitle`. It wraps rather than being cut.
  final String title;

  /// The second line in Caption, or null for none.
  final String? subtitle;

  /// What comes between the box and the title: a logo, usually.
  final AppRowLeading leading;

  /// A short tag at the end, such as "Your pick", or null for none.
  final String? tag;

  /// Whether a Line hairline runs across the top of the row.
  final bool divider;

  @override
  AppCheckboxRow copyWith({bool? divider}) => AppCheckboxRow(
    key: key,
    checked: checked,
    onChanged: onChanged,
    title: title,
    subtitle: subtitle,
    leading: leading,
    tag: tag,
    divider: divider ?? this.divider,
  );

  @override
  Widget build(BuildContext context) {
    final position = ListCardPosition.maybeOf(context);
    final onChanged = this.onChanged;
    final leading = this.leading;
    final content = Container(
      decoration: BoxDecoration(
        color: position == null ? AppColors.white : null,
        border: divider
            ? Border(
                top: BorderSide(
                  color: AppColors.line,
                  width: AppStrokes.hairline,
                ),
              )
            : null,
      ),
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.rowPaddingX,
        vertical: AppSpacing.rowPaddingY,
      ),
      child: Row(
        children: [
          _Box(checked: checked, enabled: onChanged != null),
          SizedBox(width: AppSpacing.s12),
          if (leading is! AppRowNoLeading) ...[
            ListRowSlot.leading(leading),
            SizedBox(width: AppSpacing.s12),
          ],
          Expanded(child: _body(context)),
        ],
      ),
    );
    return InteractiveSurface(
      shape: _shape(position),
      onTap: onChanged == null ? null : () => onChanged(!checked),
      // Announced as a checkbox, not a button.
      button: false,
      insetFocusRing: true,
      // Merges into the surface's node, with the texts.
      child: Semantics(checked: checked, child: content),
    );
  }

  // As `AppListRow`: square alone; the card's inner corners at its ends.
  OutlinedBorder _shape(ListCardPosition? position) {
    if (position == null) return const RoundedRectangleBorder();
    final inner = AppRadii.card - Radius.circular(AppStrokes.hairline);
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: position.first ? inner : Radius.zero,
        bottom: position.last ? inner : Radius.zero,
      ),
    );
  }

  Widget _body(BuildContext context) {
    final text = context.appText;
    final subtitle = this.subtitle;
    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(isolate(title), style: text.rowTitle),
        if (subtitle != null)
          Text(
            subtitle,
            style: text.caption.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
      ],
    );
    final tag = this.tag;
    if (tag == null) return texts;
    return ListRowBody(
      texts: texts,
      trailing: ListRowSlot.trailing(AppRowTrailing.badge(tag)),
      gap: AppSpacing.s12,
    );
  }
}

// The square box: Navy with a white check when ticked; a Control outline
// when not; filled grey with a lighter outline when disabled (AP.4).
class _Box extends StatelessWidget {
  const _Box({required this.checked, required this.enabled});

  final bool checked;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    // The ticked look is `AppListRow`'s checkbox leading; the row's own
    // Semantics carries the state, so the slot's is merged away.
    if (checked) return const ListRowSlot.leading(AppRowLeading.checkbox(true));
    return SizedBox.square(
      dimension: AppSizes.checkbox,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: enabled ? null : AppColors.skeletonSoft,
          border: Border.all(
            color: enabled ? AppColors.control : AppColors.lineStrong,
            width: AppStrokes.checkbox,
          ),
          borderRadius: AppRadii.tagBorder,
        ),
      ),
    );
  }
}
