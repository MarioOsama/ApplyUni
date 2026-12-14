import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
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

export 'package:apply_uni_app/core/widgets/app_list_row_parts.dart';

/// A row of a list: a university, a programme, a document, a choice
/// (C:ListRow, FR-021).
///
/// Leading [AppRowLeading] option, then the [title] (bold, wrapping) over
/// an optional [subtitle], then a trailing [AppRowTrailing] option at the
/// end edge. Everything is centred vertically and mirrors in Arabic.
///
/// - Names are bidi-isolated inside the row (research R8): [title] and
///   [subtitleName]; the price trailing is forced left to right. Callers
///   pass raw strings.
/// - With [onTap] the row gets the derived pressed overlay and a keyboard
///   focus ring drawn inside its box, since a full-width row has no room
///   for one outside it. Without [onTap] it is plain content: not dimmed,
///   not announced as disabled (contract rule 3 covers controls only).
/// - A screen reader reads the row as one item: title, subtitle and any
///   trailing text, plus the checked state of a checkbox and the selected
///   state of a check.
/// - An [accent] row is an action, such as "Sign out" (spec 003, A.11): its
///   title and leading glyph are Raspberry Deep instead of Ink and Navy.
/// - The trailing takes the width it needs, but never squeezes the title
///   narrower than its longest word; past that a badge ellipsizes, but
///   never below its padding plus one "…" (see `ListRowBody` for the full
///   rule).
///
/// The row fills its parent's width, which must be bounded, as with
/// `ListTile`. It answers intrinsic queries, so it can sit under
/// `IntrinsicHeight`. Stacked rows go in an `AppListCard`, which adds the
/// dividers.
class AppListRow extends StatelessWidget implements AppListCardRow {
  /// Creates a row showing [title], with [leading] before it and
  /// [trailing] after it.
  ///
  /// [subtitle] is a second line in Caption; [subtitleName], when given,
  /// leads it as `name · subtitle`, for a university name next to a fee.
  /// [divider] draws a Line hairline across the top, for a row stacked
  /// under another.
  const AppListRow({
    required this.title,
    required this.leading,
    required this.trailing,
    this.subtitle,
    this.subtitleName,
    this.divider = false,
    this.accent = false,
    this.semanticLabel,
    this.onTap,
    super.key,
  });

  /// The row's name, in `rowTitle`. It wraps rather than being cut.
  final String title;

  /// The second line, or null for none.
  final String? subtitle;

  /// A name leading the [subtitle], or null for none.
  final String? subtitleName;

  /// What comes before the title.
  final AppRowLeading leading;

  /// What comes at the end.
  final AppRowTrailing trailing;

  /// Whether a Line hairline runs across the top of the row.
  final bool divider;

  /// Whether the title and an icon leading are Raspberry Deep, for an
  /// action row.
  final bool accent;

  /// What a screen reader says for the whole row, in place of its texts, or
  /// null to read the title, subtitle and trailing as they are. For a row
  /// whose title alone is ambiguous, such as a phone number under a country
  /// heading (spec 009, ST.9).
  final String? semanticLabel;

  /// Called when the row is tapped, or null for a row that is plain
  /// content.
  final VoidCallback? onTap;

  /// A copy of this row with [divider] replaced: how `AppListCard` adds
  /// the dividers between rows it is given.
  @override
  AppListRow copyWith({bool? divider}) => AppListRow(
    key: key,
    title: title,
    subtitle: subtitle,
    subtitleName: subtitleName,
    leading: leading,
    trailing: trailing,
    divider: divider ?? this.divider,
    accent: accent,
    semanticLabel: semanticLabel,
    onTap: onTap,
  );

  @override
  Widget build(BuildContext context) {
    final position = ListCardPosition.maybeOf(context);
    final leading = this.leading;

    final content = Container(
      // Inside a card the card's white shows through (see
      // ListCardPosition); a standalone row is white as in the export.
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
          if (leading is! AppRowNoLeading) ...[
            ListRowSlot.leading(leading, accent: accent),
            SizedBox(width: AppSpacing.s12),
          ],
          Expanded(child: _body(context)),
        ],
      ),
    );

    final selected = trailing is AppRowCheckTrailing ? true : null;
    final onTap = this.onTap;
    final label = semanticLabel;
    if (onTap == null) {
      // Still one item for screen readers: the container keeps the texts of
      // stacked plain rows from merging into one node.
      return Semantics(
        container: true,
        selected: selected,
        label: label,
        child: label == null ? content : ExcludeSemantics(child: content),
      );
    }
    return InteractiveSurface(
      semanticLabel: label,
      shape: _shape(position),
      onTap: onTap,
      // A row opens or picks something; it is not announced as a button.
      button: false,
      selected: selected,
      // Full width: an outside ring would leave the screen at the sides
      // and fall under the next row.
      insetFocusRing: true,
      child: label == null ? content : ExcludeSemantics(child: content),
    );
  }

  /// Square for a standalone row. In a card, the first and last rows take
  /// the card's inner corners, so the pressed overlay stays inside the
  /// card and the inset focus ring follows its outline.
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

  /// The title and subtitle, and the trailing at the end edge.
  Widget _body(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final name = subtitleName;
    final sub = subtitle;
    // The export's ` · ` separator, between two values of any language. The
    // space before the dot is a no-break space, so a wrapped line never
    // starts with the dot (Arabic at text scale 1.3).
    final subtitleLine = switch ((name, sub)) {
      (null, null) => null,
      (final String n, null) => isolate(n),
      (null, final String s) => s,
      (final String n, final String s) => '${isolate(n)}\u00A0· $s',
    };

    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isolate(title),
          style: accent
              ? text.rowTitle.copyWith(color: AppColors.raspberryDeep)
              : text.rowTitle,
        ),
        if (subtitleLine != null)
          Text(
            subtitleLine,
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
      ],
    );

    final trailing = this.trailing;
    if (trailing is AppRowNoTrailing) return texts;
    return ListRowBody(
      texts: texts,
      trailing: ListRowSlot.trailing(trailing),
      gap: AppSpacing.s12,
    );
  }
}
