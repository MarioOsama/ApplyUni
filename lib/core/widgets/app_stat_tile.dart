import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/src/content_text.dart';
import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:apply_uni_app/core/widgets/src/word_fit.dart';
import 'package:flutter/material.dart';

enum _StatTileVariant { outline, detail, fee }

/// A labelled value: a programme fact or the fee figure (C:StatTile,
/// FR-023).
///
/// - [AppStatTile.outline]: a compact white tile, for a row of facts.
/// - [AppStatTile.detail]: a white tile with an icon before the label.
/// - [AppStatTile.fee]: the Blush fee card with the large figure, an
///   optional highlight line (P.1's scholarship) and an optional note.
///
/// Like the export's block element, it fills the width its parent allows
/// (its content width when that width is unbounded). Labels wrap at spaces
/// onto a second line and end in an ellipsis only past that; a single word
/// wider than the tile is drawn just small enough to fit whole, so a narrow
/// tile at a large text size never cuts or splits it (Maro, 2026-11-09);
/// values and the note wrap, so nothing the student needs is cut off. It
/// is not interactive, and a screen reader reads the label, value and note
/// as one item.
class AppStatTile extends StatelessWidget {
  /// A white tile with a Line border: the label in slate above the value.
  const AppStatTile.outline({
    required this.label,
    required this.value,
    super.key,
  }) : icon = null,
       note = null,
       highlight = null,
       _variant = _StatTileVariant.outline;

  /// A white tile with a Line border: [icon] and the label in slate, above
  /// the value.
  const AppStatTile.detail({
    required this.label,
    required this.value,
    required IconData this.icon,
    super.key,
  }) : note = null,
       highlight = null,
       _variant = _StatTileVariant.detail;

  /// The Blush fee card: the label, the fee figure, an optional
  /// [highlight] and an optional [note].
  ///
  /// [value] is printed exactly as passed (no number or currency
  /// formatting) and always left to right, so a fee such as
  /// `7,000 – 9,000 USD` keeps its order in Arabic (research R8).
  const AppStatTile.fee({
    required this.label,
    required this.value,
    this.highlight,
    this.note,
    super.key,
  }) : icon = null,
       _variant = _StatTileVariant.fee;

  /// What the value is, for example "Duration" or "Fees from".
  final String label;

  /// The value, shown as passed.
  final String value;

  /// The icon before the label; set only by [AppStatTile.detail].
  final IconData? icon;

  /// The small print under the fee; only [AppStatTile.fee] takes one.
  final String? note;

  /// A line under the fee figure, after a badge-percent icon, in bold
  /// Raspberry Deep: P.1's scholarship as the catalogue sends it (spec
  /// 005, Maro 2026-11-09). It wraps and is never cut. Only
  /// [AppStatTile.fee] takes one; the caller isolates server text.
  final String? highlight;

  final _StatTileVariant _variant;

  @override
  Widget build(BuildContext context) {
    final isFee = _variant == _StatTileVariant.fee;
    final padding = switch (_variant) {
      _StatTileVariant.outline => EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s10,
      ),
      _StatTileVariant.detail => EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s12,
      ),
      _StatTileVariant.fee => EdgeInsetsDirectional.all(AppSpacing.s16),
    };

    return MergeSemantics(
      child: FillWidth(
        // A Container, not a DecoratedBox, so the padding starts inside the
        // border as in the export's CSS box.
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: isFee ? AppColors.blush : AppColors.white,
            border: Border.all(
              color: isFee ? AppColors.blushLine : AppColors.line,
              width: AppStrokes.hairline,
            ),
            borderRadius: isFee ? AppRadii.cardBorder : AppRadii.fieldBorder,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: switch (_variant) {
              _StatTileVariant.outline => _outline(context),
              _StatTileVariant.detail => _detail(context),
              _StatTileVariant.fee => _fee(context),
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _outline(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    return [
      _Label(
        label,
        style: text.statLabel.copyWith(color: colors.textSecondary),
      ),
      Text(value, style: text.statValue.copyWith(color: colors.textPrimary)),
    ];
  }

  List<Widget> _detail(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    return [
      // `min` with a loose Flexible: the label wraps in a bounded width
      // and the row hugs its content in an unbounded one, without throwing.
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decorative: the label next to it says what the value is.
          Icon(
            icon,
            size: AppIconSizes.inlineTiny,
            color: colors.textSecondary,
          ),
          SizedBox(width: AppSpacing.s6),
          Flexible(
            child: _Label(
              label,
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
      Text(
        value,
        style: text.detailValue.copyWith(color: colors.textPrimary),
      ),
    ];
  }

  List<Widget> _fee(BuildContext context) {
    final text = context.appText;
    final note = this.note;
    final highlight = this.highlight;
    return [
      // Raspberry Deep on Blush is 5.51:1 (research R6).
      _Label(label, style: text.label.copyWith(color: AppColors.raspberryDeep)),
      Text(
        ltr(value),
        style: text.display.copyWith(color: context.appColors.textPrimary),
      ),
      if (highlight != null)
        Padding(
          padding: EdgeInsetsDirectional.only(bottom: AppSpacing.s4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Decorative: the line says what it is.
              Padding(
                padding: EdgeInsetsDirectional.only(top: AppSpacing.s2),
                child: Icon(
                  AppIcons.badgePercent,
                  size: AppIconSizes.inlineTiny,
                  color: AppColors.raspberryDeep,
                ),
              ),
              SizedBox(width: AppSpacing.s6),
              Expanded(
                child: Text(
                  highlight,
                  style: text.tag.copyWith(color: AppColors.raspberryDeep),
                ),
              ),
            ],
          ),
        ),
      if (note != null)
        Text(note, style: text.feeNote.copyWith(color: AppColors.navy)),
    ];
  }
}

/// A label of two lines at most, wrapped at spaces and ending in an
/// ellipsis past that. A word wider than the tile is drawn just small
/// enough to fit whole rather than split ([WordFit]; Maro, 2026-11-09).
class _Label extends StatelessWidget {
  const _Label(this.text, {required this.style});

  static const int maxLines = 2;

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => WordFit(
    child: ContentText(
      text,
      style: style,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    ),
  );
}
