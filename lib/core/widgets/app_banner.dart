import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:flutter/material.dart';

enum _BannerTone { info, tint, error, warning, offline }

/// A message block: guidance, a confirmation note, a form error or the
/// offline notice (C:Banner, FR-020).
///
/// - [AppBanner.info]: a white card with a Line border, for guidance such
///   as how fees are shown.
/// - [AppBanner.tint]: a borderless Ghost block, for a softer note.
/// - [AppBanner.error]: the Blush card with a Raspberry border, for what
///   must be fixed before going on.
/// - [AppBanner.warning]: the Apricot Tint card with an Apricot border, for
///   what needs doing before going on but is not a fault.
/// - [AppBanner.offline]: the Navy bar shown while the device is offline.
///
/// Like the export's block element, it fills the width its parent allows
/// (its content width when that width is unbounded), and the text wraps
/// rather than being cut off. It is not interactive. A screen reader reads
/// it as one item: the icon is decorative, because the text already says
/// everything the icon hints at.
class AppBanner extends StatelessWidget {
  /// A white card with a Line border and an icon, for guidance.
  ///
  /// [icon] defaults to [AppIcons.info], the export's default. An optional
  /// [title] is a bold lead-in to [body], in the same paragraph.
  const AppBanner.info({
    required this.body,
    this.title,
    IconData? icon,
    super.key,
  }) : icon = icon ?? AppIcons.info,
       _tone = _BannerTone.info;

  /// A borderless Ghost block with an icon, for a softer note.
  ///
  /// [icon] defaults to [AppIcons.info], the export's default. An optional
  /// [title] is a bold lead-in to [body], in the same paragraph.
  const AppBanner.tint({
    required this.body,
    this.title,
    IconData? icon,
    super.key,
  }) : icon = icon ?? AppIcons.info,
       _tone = _BannerTone.tint;

  /// The Blush card with a Raspberry border and an alert icon: a bold
  /// [title] on its own line above [body], or [body] alone when there is
  /// no title, as A.7 draws it (spec 004).
  const AppBanner.error({
    required this.body,
    this.title,
    super.key,
  }) : icon = AppIcons.circleAlert,
       _tone = _BannerTone.error;

  /// The Apricot Tint card with an Apricot border and an alert icon, for an
  /// action the student still has to take (the "action-needed" tone, FR-003
  /// of spec 002): a bold [title] on its own line above [body], or [body]
  /// alone when there is no title. Drawn from the tokens, like
  /// [AppBanner.error], which it mirrors in layout.
  const AppBanner.warning({
    required this.body,
    this.title,
    super.key,
  }) : icon = AppIcons.circleAlert,
       _tone = _BannerTone.warning;

  /// The Navy bar with a wifi-off icon and white text, shown while the
  /// device is offline.
  const AppBanner.offline({required this.body, super.key})
    : title = null,
      icon = AppIcons.wifiOff,
      _tone = _BannerTone.offline;

  /// The message.
  final String body;

  /// The bold lead-in (info, tint) or heading (error); null when there is
  /// none. The offline bar never has one.
  final String? title;

  /// The icon at the start. Info and tint take it from the caller; error
  /// and offline always use their designed icon.
  final IconData icon;

  final _BannerTone _tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isOffline = _tone == _BannerTone.offline;

    final padding = switch (_tone) {
      _BannerTone.info ||
      _BannerTone.error ||
      _BannerTone.warning => EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s14,
      ),
      // The tint export pads 14 on every side, not 16 at the ends.
      _BannerTone.tint => EdgeInsetsDirectional.all(AppSpacing.s14),
      _BannerTone.offline => EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s10,
      ),
    };

    final decoration = switch (_tone) {
      _BannerTone.info => BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
        borderRadius: AppRadii.cardBorder,
      ),
      _BannerTone.tint => BoxDecoration(
        color: AppColors.ghost,
        borderRadius: AppRadii.fieldBorder,
      ),
      _BannerTone.error => BoxDecoration(
        color: colors.errorSurface,
        border: Border.all(
          color: colors.errorBorder,
          width: AppStrokes.outline,
        ),
        borderRadius: AppRadii.cardBorder,
      ),
      _BannerTone.warning => BoxDecoration(
        color: colors.warningSurface,
        border: Border.all(color: colors.warning, width: AppStrokes.outline),
        borderRadius: AppRadii.cardBorder,
      ),
      _BannerTone.offline => BoxDecoration(
        color: colors.info,
        borderRadius: AppRadii.bubbleBorder,
      ),
    };

    return MergeSemantics(
      child: FillWidth(
        // A Container, not a DecoratedBox, so the padding starts inside the
        // border as in the export's CSS box.
        child: Container(
          padding: padding,
          decoration: decoration,
          child: Row(
            // `min` with a loose Flexible: the text wraps in a bounded width
            // (FillWidth makes the row full width there anyway) and the row
            // hugs its content in an unbounded one instead of throwing.
            mainAxisSize: MainAxisSize.min,
            // The offline bar is one line, centred on the icon; the cards
            // hang the icon beside the first line of a wrapping paragraph.
            crossAxisAlignment: isOffline
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              _icon(context),
              SizedBox(width: isOffline ? AppSpacing.s10 : AppSpacing.s12),
              Flexible(child: _text(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _icon(BuildContext context) {
    final colors = context.appColors;
    final (size, color) = switch (_tone) {
      _BannerTone.info => (AppIconSizes.row, AppColors.navy),
      _BannerTone.tint => (AppIconSizes.rowLarge, AppColors.navy),
      // Raspberry Deep on Blush is 5.51:1 (research R6).
      _BannerTone.error => (AppIconSizes.rowLarge, colors.error),
      // Navy: Apricot on Apricot Tint is too faint for an icon that carries
      // the tone, and the text says the same.
      _BannerTone.warning => (AppIconSizes.rowLarge, AppColors.navy),
      _BannerTone.offline => (AppIconSizes.inline, colors.infoInverse),
    };
    // No semanticLabel: Icon then adds nothing to the semantics tree, so
    // the banner is announced by its text alone.
    final glyph = Icon(icon, size: size, color: color);
    if (_tone == _BannerTone.offline) return glyph;
    // The export nudges the icon down (margin-top 2; 1 on error, which has
    // no token) so it sits on the first line of text rather than above it.
    return Padding(
      padding: EdgeInsetsDirectional.only(top: AppSpacing.s2),
      child: glyph,
    );
  }

  Widget _text(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final title = this.title;
    switch (_tone) {
      case _BannerTone.offline:
        // White on Navy is about 15:1, well above the 4.5:1 minimum.
        return Text(
          body,
          style: text.label.copyWith(color: colors.infoInverse),
        );
      case _BannerTone.error:
      case _BannerTone.warning:
        // The title sits directly on the body: the export has no gap.
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null)
              Text(
                title,
                style: text.bodyStrong.copyWith(color: colors.textPrimary),
              ),
            Text(body, style: text.bodySmall.copyWith(color: AppColors.navy)),
          ],
        );
      case _BannerTone.info:
      case _BannerTone.tint:
        // Navy, as the export draws it, also on Ghost (Maro, 2026-10-25).
        final style =
            (_tone == _BannerTone.info ? text.bodySmallLoose : text.bodyNote)
                .copyWith(color: AppColors.navy);
        // The title is a bold run at the start of the same paragraph
        // (`<b>title </b>body` in C:Banner), so it wraps with the body and
        // there is never a gap to manage.
        // An empty title counts as none, as in the export (`!!title`), so
        // no stray bold space leads the body.
        return Text.rich(
          TextSpan(
            children: [
              if (title != null && title.isNotEmpty)
                TextSpan(
                  text: '$title ',
                  style: style.copyWith(fontWeight: AppFontWeights.bold),
                ),
              TextSpan(text: body),
            ],
          ),
          style: style,
        );
    }
  }
}
